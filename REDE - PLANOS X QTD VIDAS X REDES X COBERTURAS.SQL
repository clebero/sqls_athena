--------------------------------------------------------------------------------
-- REDE - Planos x Qtd Vidas x Redes x Coberturas
--------------------------------------------------------------------------------


WITH
    exc AS (   -- coberturas de contrato cancelado/nao ativo (o NOT IN do original)
        SELECT DISTINCT cb.nnumeplan, cb.nnumecober
        FROM hssercob er
                 JOIN hsscober cb
                      ON cb.nnumecober = er.nnumecober
                 JOIN hsstitu t
                      ON t.nnumetitu = cb.nnumetitu
        WHERE cb.csitucober = 'A'
          AND (t.csitutitu <> 'A' OR t.dsitutitu < SYSDATE)
    ),
    cid AS (
        SELECT a.nnumeplan,
               LISTAGG(a.cnomeabgmu, ';') WITHIN GROUP (ORDER BY a.cnomeabgmu) AS v
FROM hssabgmu a
WHERE a.nnumeplan IS NOT NULL
  AND EXISTS (SELECT 1 FROM hssplan pp WHERE pp.nnumeplan = a.nnumeplan)
GROUP BY a.nnumeplan
    ),
    rcp AS (
SELECT x.nnumeplan,
    LISTAGG(r.cnomeredea, ';') WITHIN GROUP (ORDER BY r.cnomeredea) AS v
FROM (SELECT DISTINCT cb.nnumeplan, nnumeredea
    FROM hsscobre co
    JOIN hsscober cb
    ON cb.nnumecober = co.nnumecober
    WHERE cb.csitucober = 'A'
    AND cb.nnumeplan IS NOT NULL
    AND EXISTS (SELECT 1 FROM hssplan pp
    WHERE pp.nnumeplan = cb.nnumeplan)
    AND cb.nnumetitu IS NULL
    AND cb.nnumecober NOT IN (SELECT e.nnumecober
    FROM exc e
    WHERE e.nnumeplan = cb.nnumeplan)) x
    JOIN hssredea r
ON r.nnumeredea = x.nnumeredea
GROUP BY x.nnumeplan
    ),
    rcc AS (
SELECT x.nnumeplan,
    LISTAGG(r.cnomeredea, ';') WITHIN GROUP (ORDER BY r.cnomeredea) AS v
FROM (SELECT DISTINCT cb.nnumeplan, nnumeredea
    FROM hsscobre co
    JOIN hsscober cb
    ON cb.nnumecober = co.nnumecober
    WHERE cb.csitucober = 'A'
    AND cb.nnumeplan IS NOT NULL
    AND EXISTS (SELECT 1 FROM hssplan pp
    WHERE pp.nnumeplan = cb.nnumeplan)
    AND cb.nnumetitu IS NOT NULL
    AND cb.nnumecober NOT IN (SELECT e.nnumecober
    FROM exc e
    WHERE e.nnumeplan = cb.nnumeplan)) x
    JOIN hssredea r
ON r.nnumeredea = x.nnumeredea
GROUP BY x.nnumeplan
    ),
    rep AS (
SELECT x.nnumeplan,
    LISTAGG(r.cnomeredea, ';') WITHIN GROUP (ORDER BY r.cnomeredea) AS v
FROM (SELECT DISTINCT cb.nnumeplan, nnumeredea
    FROM hssercob er
    JOIN hsscober cb
    ON cb.nnumecober = er.nnumecober
    WHERE cb.csitucober = 'A'
    AND cb.nnumeplan IS NOT NULL
    AND EXISTS (SELECT 1 FROM hssplan pp
    WHERE pp.nnumeplan = cb.nnumeplan)
    AND cb.nnumetitu IS NULL
    AND cb.nnumecober NOT IN (SELECT e.nnumecober
    FROM exc e
    WHERE e.nnumeplan = cb.nnumeplan)) x
    JOIN hssredea r
ON r.nnumeredea = x.nnumeredea
GROUP BY x.nnumeplan
    ),
    rec AS (
SELECT x.nnumeplan,
    LISTAGG(r.cnomeredea, ';') WITHIN GROUP (ORDER BY r.cnomeredea) AS v
FROM (SELECT DISTINCT cb.nnumeplan, nnumeredea
    FROM hssercob er
    JOIN hsscober cb
    ON cb.nnumecober = er.nnumecober
    WHERE cb.csitucober = 'A'
    AND cb.nnumeplan IS NOT NULL
    AND EXISTS (SELECT 1 FROM hssplan pp
    WHERE pp.nnumeplan = cb.nnumeplan)
    AND cb.nnumetitu IS NOT NULL
    AND cb.nnumecober NOT IN (SELECT e.nnumecober
    FROM exc e
    WHERE e.nnumeplan = cb.nnumeplan)) x
    JOIN hssredea r
ON r.nnumeredea = x.nnumeredea
GROUP BY x.nnumeplan
    ),
    cco AS (
SELECT x.nnumeplan,
    LISTAGG(t2.ccodititu, ';') WITHIN GROUP (ORDER BY t2.ccodititu) AS v
FROM (SELECT DISTINCT cb.nnumeplan, cb.nnumetitu
    FROM hsscobre co
    JOIN hsscober cb
    ON cb.nnumecober = co.nnumecober
    JOIN hsstitu t
    ON t.nnumetitu = cb.nnumetitu
    WHERE cb.csitucober = 'A'
    AND cb.nnumeplan IS NOT NULL
    AND EXISTS (SELECT 1 FROM hssplan pp
    WHERE pp.nnumeplan = cb.nnumeplan)
    AND (t.csitutitu = 'A' OR t.dsitutitu >= SYSDATE)) x
    JOIN hsstitu t2
ON t2.nnumetitu = x.nnumetitu
GROUP BY x.nnumeplan
    ),
    cer AS (
SELECT x.nnumeplan,
    LISTAGG(t2.ccodititu, ';') WITHIN GROUP (ORDER BY t2.ccodititu) AS v
FROM (SELECT DISTINCT cb.nnumeplan, cb.nnumetitu
    FROM hssercob er
    JOIN hsscober cb
    ON cb.nnumecober = er.nnumecober
    JOIN hsstitu t
    ON t.nnumetitu = cb.nnumetitu
    WHERE cb.csitucober = 'A'
    AND cb.nnumeplan IS NOT NULL
    AND EXISTS (SELECT 1 FROM hssplan pp
    WHERE pp.nnumeplan = cb.nnumeplan)
    AND (t.csitutitu = 'A' OR t.dsitutitu >= SYSDATE)) x
    JOIN hsstitu t2
ON t2.nnumetitu = x.nnumetitu
GROUP BY x.nnumeplan
    )
SELECT DISTINCT v.regiao,
                v.cod_plano,
                v.plano,
                v.id_plano,
                v.reg_ans,
                v.situacao_plano,
                v.qtd_vidas,
                v.rede,
                v.abrangencia_geografica,
                v.segmentacao_plano,
                cid.v                  AS cidades,
                v.classif_plano,
                rcp.v                  AS rede_cobertura_plano,
                rcc.v                  AS rede_cobertura_contrato,
                rep.v                  AS exceto_rede_cobertura_plano,
                rec.v                  AS exceto_rede_cobertura_contrato,
                cco.v                  AS contrato_rede_cobertura,
                cer.v                  AS contrato_exceto_rede_cobertura
FROM (
         -- Ramo 1 — beneficiário ativo ou cancelamento futuro, COM rede de atendimento
         SELECT 'Sudeste'                        AS regiao,
                p.ccodiplan                      AS cod_plano,
                p.cdescplan                      AS plano,
                dp.nnumeplan                     AS id_plano,
                p.nrgmsplan                      AS reg_ans,
                DECODE(p.csituplan,
                       'A', 'Ativo',
                       'C', 'Cancelado',
                       'O', 'Suspenso Operadora',
                       'S', 'Suspenso ANS')      AS situacao_plano,
                TO_CHAR(COUNT(u.nnumeusua))      AS qtd_vidas,
                RETORNA_NOME_REDE_ATENDIMENTO(dp.nnumeredea) AS rede,
                DECODE(p.cabraplan,
                       '1', 'Nacional',
                       '2', 'Grupo de estados',
                       '3', 'Estadual',
                       '4', 'Grupo de municípios',
                       '5', 'Municipal')         AS abrangencia_geografica,
                DECODE(p.ccobeplan,
                       '01', 'Ambulatorial (01)',
                       '02', 'Hospitalar com obstetrícia (02)',
                       '03', 'Hospitalar sem obstetrícia (03)',
                       '04', 'Odontológico (04)',
                       '05', 'Referência (05)',
                       '06', 'Ambulatorial mais Hospitalar com obstetrícia (06)',
                       '07', 'Ambulatorial mais Hospitalar sem obstetrícia (07)',
                       '08', 'Ambulatorial mais odontológico (08)',
                       '09', 'Hospitalar com obstetrícia mais odontológico (09)',
                       '10', 'Hospitalar sem obstetrícia mais odontológico (10)',
                       '11', 'Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)',
                       '12', 'Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)',
                       '90', 'Outros (90)',
                       '91', 'Outros 1 (91)',
                       '92', 'Outros 2 (92)',
                       '93', 'Outros 3 (93)')    AS segmentacao_plano,
                (SELECT cl.cdescclpla
                 FROM hssclpla cl
                 WHERE cl.nnumeclpla = p.nnumeclpla)     AS classif_plano
         FROM hssplan p
                  JOIN hssredpl dp
                       ON dp.nnumeplan = p.nnumeplan
                  JOIN hssusua u
                       ON u.nnumeplan = p.nnumeplan
         WHERE (u.csituusua = 'A' OR u.dsituusua >= SYSDATE)
           AND p.nnumeplan = :PLANO
         GROUP BY p.ccodiplan,
                  p.cdescplan,
                  p.nrgmsplan,
                  p.csituplan,
                  p.cabraplan,
                  p.ccobeplan,
                  p.nnumeplan,
                  p.nnumeclpla,
                  dp.nnumeplan,
                  dp.nnumeredea
         UNION ALL

         -- Ramo 2 — beneficiário cancelado em data anterior, SEM rede de atendimento
         SELECT 'Sudeste'                        AS regiao,
                p.ccodiplan                      AS cod_plano,
                p.cdescplan                      AS plano,
                p.nnumeplan                      AS id_plano,
                p.nrgmsplan                      AS reg_ans,
                DECODE(p.csituplan,
                       'A', 'Ativo',
                       'C', 'Cancelado',
                       'O', 'Suspenso Operadora',
                       'S', 'Suspenso ANS')      AS situacao_plano,
                '0'                              AS qtd_vidas,
                ''                               AS rede,
                DECODE(p.cabraplan,
                       '1', 'Nacional',
                       '2', 'Grupo de estados',
                       '3', 'Estadual',
                       '4', 'Grupo de municípios',
                       '5', 'Municipal')         AS abrangencia_geografica,
                DECODE(p.ccobeplan,
                       '01', 'Ambulatorial (01)',
                       '02', 'Hospitalar com obstetrícia (02)',
                       '03', 'Hospitalar sem obstetrícia (03)',
                       '04', 'Odontológico (04)',
                       '05', 'Referência (05)',
                       '06', 'Ambulatorial mais Hospitalar com obstetrícia (06)',
                       '07', 'Ambulatorial mais Hospitalar sem obstetrícia (07)',
                       '08', 'Ambulatorial mais odontológico (08)',
                       '09', 'Hospitalar com obstetrícia mais odontológico (09)',
                       '10', 'Hospitalar sem obstetrícia mais odontológico (10)',
                       '11', 'Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)',
                       '12', 'Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)',
                       '90', 'Outros (90)',
                       '91', 'Outros 1 (91)',
                       '92', 'Outros 2 (92)',
                       '93', 'Outros 3 (93)')    AS segmentacao_plano,
                (SELECT cl.cdescclpla
                 FROM hssclpla cl
                 WHERE cl.nnumeclpla = p.nnumeclpla)     AS classif_plano
         FROM hssplan p
                  JOIN hssusua u
                       ON u.nnumeplan = p.nnumeplan
         WHERE u.csituusua = 'C'
           AND u.dsituusua < SYSDATE
           AND NOT EXISTS (
             SELECT 1
             FROM hssredpl rp
             WHERE rp.nnumeplan = p.nnumeplan
         )
           AND NOT EXISTS (
             SELECT 1
             FROM hssusua us
             WHERE us.nnumeplan = p.nnumeplan
               AND (us.csituusua = 'A' OR us.dsituusua >= SYSDATE)
         )
           AND p.nnumeplan = :PLANO
         GROUP BY p.ccodiplan,
                  p.cdescplan,
                  p.nrgmsplan,
                  p.csituplan,
                  p.cabraplan,
                  p.ccobeplan,
                  p.nnumeplan,
                  p.nnumeclpla
         UNION ALL

         -- Ramo 3 — beneficiário ativo ou cancelamento futuro, SEM rede de atendimento
         SELECT 'Sudeste'                        AS regiao,
                p.ccodiplan                      AS cod_plano,
                p.cdescplan                      AS plano,
                p.nnumeplan                      AS id_plano,
                p.nrgmsplan                      AS reg_ans,
                DECODE(p.csituplan,
                       'A', 'Ativo',
                       'C', 'Cancelado',
                       'O', 'Suspenso Operadora',
                       'S', 'Suspenso ANS')      AS situacao_plano,
                TO_CHAR(COUNT(u.nnumeusua))      AS qtd_vidas,
                ''                               AS rede,
                DECODE(p.cabraplan,
                       '1', 'Nacional',
                       '2', 'Grupo de estados',
                       '3', 'Estadual',
                       '4', 'Grupo de municípios',
                       '5', 'Municipal')         AS abrangencia_geografica,
                DECODE(p.ccobeplan,
                       '01', 'Ambulatorial (01)',
                       '02', 'Hospitalar com obstetrícia (02)',
                       '03', 'Hospitalar sem obstetrícia (03)',
                       '04', 'Odontológico (04)',
                       '05', 'Referência (05)',
                       '06', 'Ambulatorial mais Hospitalar com obstetrícia (06)',
                       '07', 'Ambulatorial mais Hospitalar sem obstetrícia (07)',
                       '08', 'Ambulatorial mais odontológico (08)',
                       '09', 'Hospitalar com obstetrícia mais odontológico (09)',
                       '10', 'Hospitalar sem obstetrícia mais odontológico (10)',
                       '11', 'Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)',
                       '12', 'Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)',
                       '90', 'Outros (90)',
                       '91', 'Outros 1 (91)',
                       '92', 'Outros 2 (92)',
                       '93', 'Outros 3 (93)')    AS segmentacao_plano,
                (SELECT cl.cdescclpla
                 FROM hssclpla cl
                 WHERE cl.nnumeclpla = p.nnumeclpla)     AS classif_plano
         FROM hssplan p
                  JOIN hssusua u
                       ON u.nnumeplan = p.nnumeplan
         WHERE (u.csituusua = 'A' OR u.dsituusua >= SYSDATE)
           AND NOT EXISTS (
             SELECT 1
             FROM hssredpl rp
             WHERE rp.nnumeplan = p.nnumeplan
         )
           AND p.nnumeplan = :PLANO
         GROUP BY p.ccodiplan,
                  p.cdescplan,
                  p.nrgmsplan,
                  p.csituplan,
                  p.cabraplan,
                  p.ccobeplan,
                  p.nnumeplan,
                  p.nnumeclpla
         UNION ALL

         -- Ramo 4 — beneficiário cancelado em data anterior, COM rede de atendimento
         SELECT 'Sudeste'                        AS regiao,
                p.ccodiplan                      AS cod_plano,
                p.cdescplan                      AS plano,
                dp.nnumeplan                     AS id_plano,
                p.nrgmsplan                      AS reg_ans,
                DECODE(p.csituplan,
                       'A', 'Ativo',
                       'C', 'Cancelado',
                       'O', 'Suspenso Operadora',
                       'S', 'Suspenso ANS')      AS situacao_plano,
                '0'                              AS qtd_vidas,
                RETORNA_NOME_REDE_ATENDIMENTO(dp.nnumeredea) AS rede,
                DECODE(p.cabraplan,
                       '1', 'Nacional',
                       '2', 'Grupo de estados',
                       '3', 'Estadual',
                       '4', 'Grupo de municípios',
                       '5', 'Municipal')         AS abrangencia_geografica,
                DECODE(p.ccobeplan,
                       '01', 'Ambulatorial (01)',
                       '02', 'Hospitalar com obstetrícia (02)',
                       '03', 'Hospitalar sem obstetrícia (03)',
                       '04', 'Odontológico (04)',
                       '05', 'Referência (05)',
                       '06', 'Ambulatorial mais Hospitalar com obstetrícia (06)',
                       '07', 'Ambulatorial mais Hospitalar sem obstetrícia (07)',
                       '08', 'Ambulatorial mais odontológico (08)',
                       '09', 'Hospitalar com obstetrícia mais odontológico (09)',
                       '10', 'Hospitalar sem obstetrícia mais odontológico (10)',
                       '11', 'Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)',
                       '12', 'Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)',
                       '90', 'Outros (90)',
                       '91', 'Outros 1 (91)',
                       '92', 'Outros 2 (92)',
                       '93', 'Outros 3 (93)')    AS segmentacao_plano,
                (SELECT cl.cdescclpla
                 FROM hssclpla cl
                 WHERE cl.nnumeclpla = p.nnumeclpla)     AS classif_plano
         FROM hssplan p
                  JOIN hssredpl dp
                       ON dp.nnumeplan = p.nnumeplan
                  JOIN hssusua u
                       ON u.nnumeplan = p.nnumeplan
         WHERE u.csituusua = 'C'
           AND u.dsituusua < SYSDATE
           AND NOT EXISTS (
             SELECT 1
             FROM hssusua us
             WHERE us.nnumeplan = p.nnumeplan
               AND (us.csituusua = 'A' OR us.dsituusua >= SYSDATE)
         )
           AND p.nnumeplan = :PLANO
         GROUP BY p.ccodiplan,
                  p.cdescplan,
                  p.nrgmsplan,
                  p.csituplan,
                  p.cabraplan,
                  p.ccobeplan,
                  p.nnumeplan,
                  p.nnumeclpla,
                  dp.nnumeplan,
                  dp.nnumeredea
         UNION ALL

         -- Ramo 5 — plano sem beneficiários, COM rede de atendimento
         SELECT 'Sudeste'                        AS regiao,
                p.ccodiplan                      AS cod_plano,
                p.cdescplan                      AS plano,
                dp.nnumeplan                     AS id_plano,
                p.nrgmsplan                      AS reg_ans,
                DECODE(p.csituplan,
                       'A', 'Ativo',
                       'C', 'Cancelado',
                       'O', 'Suspenso Operadora',
                       'S', 'Suspenso ANS')      AS situacao_plano,
                '0'                              AS qtd_vidas,
                RETORNA_NOME_REDE_ATENDIMENTO(dp.nnumeredea) AS rede,
                DECODE(p.cabraplan,
                       '1', 'Nacional',
                       '2', 'Grupo de estados',
                       '3', 'Estadual',
                       '4', 'Grupo de municípios',
                       '5', 'Municipal')         AS abrangencia_geografica,
                DECODE(p.ccobeplan,
                       '01', 'Ambulatorial (01)',
                       '02', 'Hospitalar com obstetrícia (02)',
                       '03', 'Hospitalar sem obstetrícia (03)',
                       '04', 'Odontológico (04)',
                       '05', 'Referência (05)',
                       '06', 'Ambulatorial mais Hospitalar com obstetrícia (06)',
                       '07', 'Ambulatorial mais Hospitalar sem obstetrícia (07)',
                       '08', 'Ambulatorial mais odontológico (08)',
                       '09', 'Hospitalar com obstetrícia mais odontológico (09)',
                       '10', 'Hospitalar sem obstetrícia mais odontológico (10)',
                       '11', 'Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)',
                       '12', 'Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)',
                       '90', 'Outros (90)',
                       '91', 'Outros 1 (91)',
                       '92', 'Outros 2 (92)',
                       '93', 'Outros 3 (93)')    AS segmentacao_plano,
                (SELECT cl.cdescclpla
                 FROM hssclpla cl
                 WHERE cl.nnumeclpla = p.nnumeclpla)     AS classif_plano
         FROM hssplan p
                  JOIN hssredpl dp
                       ON dp.nnumeplan = p.nnumeplan
         WHERE 1 = 1
           AND NOT EXISTS (
             SELECT 1
             FROM hssusua us
             WHERE us.nnumeplan = p.nnumeplan
         )
           AND p.nnumeplan = :PLANO
         GROUP BY p.ccodiplan,
                  p.cdescplan,
                  p.nrgmsplan,
                  p.csituplan,
                  p.cabraplan,
                  p.ccobeplan,
                  p.nnumeplan,
                  p.nnumeclpla,
                  dp.nnumeplan,
                  dp.nnumeredea
         UNION ALL

         -- Ramo 6 — plano sem beneficiários, SEM rede de atendimento
         SELECT 'Sudeste'                        AS regiao,
                p.ccodiplan                      AS cod_plano,
                p.cdescplan                      AS plano,
                p.nnumeplan                      AS id_plano,
                p.nrgmsplan                      AS reg_ans,
                DECODE(p.csituplan,
                       'A', 'Ativo',
                       'C', 'Cancelado',
                       'O', 'Suspenso Operadora',
                       'S', 'Suspenso ANS')      AS situacao_plano,
                '0'                              AS qtd_vidas,
                ''                               AS rede,
                DECODE(p.cabraplan,
                       '1', 'Nacional',
                       '2', 'Grupo de estados',
                       '3', 'Estadual',
                       '4', 'Grupo de municípios',
                       '5', 'Municipal')         AS abrangencia_geografica,
                DECODE(p.ccobeplan,
                       '01', 'Ambulatorial (01)',
                       '02', 'Hospitalar com obstetrícia (02)',
                       '03', 'Hospitalar sem obstetrícia (03)',
                       '04', 'Odontológico (04)',
                       '05', 'Referência (05)',
                       '06', 'Ambulatorial mais Hospitalar com obstetrícia (06)',
                       '07', 'Ambulatorial mais Hospitalar sem obstetrícia (07)',
                       '08', 'Ambulatorial mais odontológico (08)',
                       '09', 'Hospitalar com obstetrícia mais odontológico (09)',
                       '10', 'Hospitalar sem obstetrícia mais odontológico (10)',
                       '11', 'Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)',
                       '12', 'Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)',
                       '90', 'Outros (90)',
                       '91', 'Outros 1 (91)',
                       '92', 'Outros 2 (92)',
                       '93', 'Outros 3 (93)')    AS segmentacao_plano,
                (SELECT cl.cdescclpla
                 FROM hssclpla cl
                 WHERE cl.nnumeclpla = p.nnumeclpla)     AS classif_plano
         FROM hssplan p
         WHERE 1 = 1
           AND NOT EXISTS (
             SELECT 1
             FROM hssusua us
             WHERE us.nnumeplan = p.nnumeplan
         )
           AND NOT EXISTS (
             SELECT 1
             FROM hssredpl rp
             WHERE rp.nnumeplan = p.nnumeplan
         )
           AND p.nnumeplan = :PLANO
         GROUP BY p.ccodiplan,
                  p.cdescplan,
                  p.nrgmsplan,
                  p.csituplan,
                  p.cabraplan,
                  p.ccobeplan,
                  p.nnumeplan,
                  p.nnumeclpla
     ) v
         LEFT JOIN cid
                   ON cid.nnumeplan = v.id_plano
         LEFT JOIN rcp
                   ON rcp.nnumeplan = v.id_plano
         LEFT JOIN rcc
                   ON rcc.nnumeplan = v.id_plano
         LEFT JOIN rep
                   ON rep.nnumeplan = v.id_plano
         LEFT JOIN rec
                   ON rec.nnumeplan = v.id_plano
         LEFT JOIN cco
                   ON cco.nnumeplan = v.id_plano
         LEFT JOIN cer
                   ON cer.nnumeplan = v.id_plano
ORDER BY v.cod_plano,
         v.qtd_vidas


-- FILTROS

-- PLANO
SELECT p.nnumeplan,
       p.ccodiplan || ' - ' || p.cdescplan ||
       CASE
           WHEN p.nrgmsplan IS NOT NULL THEN ' (ANS ' || p.nrgmsplan || ')'
           END
FROM hssplan p
ORDER BY 2