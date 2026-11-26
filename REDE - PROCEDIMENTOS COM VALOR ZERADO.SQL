--REDE - Procedimentos com valor zerado

SELECT tabela,
       id_tabela,
       codigo,
       procedimento,
       vigencia
FROM (
         SELECT t.cdesctabe    AS tabela,
                t.nnumetabe    AS id_tabela,
                v.ccodipmed    AS codigo,
                m.cnomepmed    AS procedimento,
                v.dvigevpro    AS vigencia,
                SOLUS.HONORARIOTABELA(
                        PROCEDIMENTO => v.ccodipmed,
                        TABELA       => t.nnumetabe,
                        DATA         => TRUNC(SYSDATE)
                )              AS valor
         FROM hsstabe t
                  JOIN hssvpro v
                       ON v.nnumetabe = t.nnumetabe
                  JOIN hsspmed m
                       ON m.ccodipmed = v.ccodipmed
         WHERE t.csitutabe = 'A'
           AND t.nnumetabe = :TABELA
           AND NVL(v.nfilmvpro, 0) = 0
           AND NVL(v.ncustvpro, 0) = 0
           AND NVL(v.nuco_vpro, 0) = 0
           AND NVL(v.nhonovpro, 0) = 0
           AND v.dvigevpro = (
             SELECT MAX(v2.dvigevpro)
             FROM hssvpro v2
             WHERE v2.nnumetabe = v.nnumetabe
               AND v2.ccodipmed = v.ccodipmed
         )
     )
WHERE valor = 0
ORDER BY tabela,
         procedimento

-- ============================================================
-- FILTROS
-- ============================================================

-- TABELA
SELECT h.nnumetabe, h.cdesctabe
FROM hsstabe h
WHERE h.csitutabe = 'A'
  AND EXISTS (
    SELECT 1
    FROM hssvpro v
    WHERE v.nnumetabe = h.nnumetabe
      AND (TRIM(v.cportvpro) IS NULL OR v.cportvpro IN ('0', '000', '0000'))
      AND NVL(v.nfilmvpro, 0) = 0
      AND NVL(v.ncustvpro, 0) = 0
      AND NVL(v.nuco_vpro, 0) = 0
      AND NVL(v.nhonovpro, 0) = 0
      AND v.dvigevpro = (
        SELECT MAX(v2.dvigevpro)
        FROM hssvpro v2
        WHERE v2.nnumetabe = v.nnumetabe
          AND v2.ccodipmed = v.ccodipmed
    )
)
ORDER BY 2