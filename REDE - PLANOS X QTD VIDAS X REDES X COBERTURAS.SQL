-- REDE - Planos x Qtd Vidas x Redes x Coberturas

select DISTINCT REGIAO
              ,COD_PLANO
              ,PLANO
              ,ID_PLANO
              ,REG_ANS
              ,SITUACAO_PLANO
              ,QTD_VIDAS
              ,REDE
              ,ABRANGENCIA_GEOGRAFICA
              ,SEGMENTACAO_PLANO
              ,CIDADES
              ,CLASSIF_PLANO
              ,REDE_COBERTURA_PLANO
              ,REDE_COBERTURA_CONTRATO
              ,EXCETO_REDE_COBERTURA_PLANO
              ,EXCETO_REDE_COBERTURA_CONTRATO
              ,CONTRATO_REDE_COBERTURA
              ,CONTRATO_EXCETO_REDE_COBERTURA
FROM
    (
----Plano com beneficiário Ativo ou Cancelamento Futuro + Rede de Atendimento
        select 'Sudeste' REGIAO
             ,p.ccodiplan COD_PLANO
             ,p.cdescplan PLANO
             ,dp.nnumeplan ID_PLANO
             ,p.nrgmsplan REG_ANS
             ,DECODE(CSITUPLAN,'A','Ativo','C','Cancelado','O','Suspenso Operadora','S','Suspenso ANS') SITUACAO_PLANO
             ,to_char(count(u.nnumeusua)) QTD_VIDAS
             ,retorna_nome_rede_atendimento(dp.nnumeredea) REDE
             ,decode(p.cabraplan,'1','Nacional'
            ,'2','Grupo de estados'
            ,'3','Estadual'
            ,'4','Grupo de municípios'
            ,'5','Municipal') ABRANGENCIA_GEOGRAFICA
             ,decode(p.ccobeplan,'01','Ambulatorial (01)'
            ,'02','Hospitalar com obstetrícia (02)'
            ,'03','Hospitalar sem obstetrícia (03)'
            ,'04','Odontológico (04)'
            ,'05','Referência (05)'
            ,'06','Ambulatorial mais Hospitalar com obstetrícia (06)'
            ,'07','Ambulatorial mais Hospitalar sem obstetrícia (07)'
            ,'08','Ambulatorial mais odontológico (08)'
            ,'09','Hospitalar com obstetrícia mais odontológico (09)'
            ,'10','Hospitalar sem obstetrícia mais odontológico (10)'
            ,'11','Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)'
            ,'12','Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)'
            ,'90','Outros (90)'
            ,'91','Outros 1 (91)'
            ,'92','Outros 2 (92)'
            ,'93','Outros 3 (93)') SEGMENTACAO_PLANO
             , (select LISTAGG(cnomeabgmu, ';') WITHIN GROUP (ORDER BY cnomeabgmu)
        FROM hssabgmu
        where nnumeplan=p.nnumeplan
--group by nnumeplan,p.nnumeplan
    ) AS CIDADES
   , (select cl.cdescclpla from hssclpla cl where cl.nnumeclpla=p.nnumeclpla) CLASSIF_PLANO
   , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
      FROM hssredea
      where 1=1
        and nnumeredea in (select distinct nnumeredea
          from hsscobre co, hsscober cb
          where 1=1
        and co.nnumecober=cb.nnumecober
        and cb.nnumeplan=p.nnumeplan
        and cb.csitucober='A'
        and cb.nnumetitu is null
        and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
          from hssercob er, hsscober cb, hsstitu t
          where 1=1
        and cb.nnumetitu=t.nnumetitu
        and er.nnumecober=cb.nnumecober
        and cb.nnumeplan=p.nnumeplan
        and cb.csitucober='A'
        and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

          )
          )
) REDE_COBERTURA_PLANO
   , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
      FROM hssredea
      where 1=1
        and nnumeredea in (select distinct nnumeredea
          from hsscobre co, hsscober cb
          where 1=1
        and co.nnumecober=cb.nnumecober
        and cb.nnumeplan=p.nnumeplan
        and cb.csitucober='A'
        and cb.nnumetitu is not null
        and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
          from hssercob er, hsscober cb, hsstitu t
          where 1=1
        and cb.nnumetitu=t.nnumetitu
        and er.nnumecober=cb.nnumecober
        and cb.nnumeplan=p.nnumeplan
        and cb.csitucober='A'
        and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

          )
          )
) REDE_COBERTURA_CONTRATO

   , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
      FROM hssredea
      where 1=1
        and nnumeredea in (select distinct nnumeredea
          from hssercob er, hsscober cb
          where 1=1
        and er.nnumecober=cb.nnumecober
        and cb.nnumeplan=p.nnumeplan
        and cb.csitucober='A'
        and cb.nnumetitu is null
        and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
          from hssercob er, hsscober cb, hsstitu t
          where 1=1
        and cb.nnumetitu=t.nnumetitu
        and er.nnumecober=cb.nnumecober
        and cb.nnumeplan=p.nnumeplan
        and cb.csitucober='A'
        and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

          )
          )
) EXCETO_REDE_COBERTURA_PLANO
   , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
      FROM hssredea
      where 1=1
        and nnumeredea in (select distinct nnumeredea
          from hssercob er, hsscober cb
          where 1=1
        and er.nnumecober=cb.nnumecober
        and cb.nnumeplan=p.nnumeplan
        and cb.csitucober='A'
        and cb.nnumetitu is not null
        and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
          from hssercob er, hsscober cb, hsstitu t
          where 1=1
        and cb.nnumetitu=t.nnumetitu
        and er.nnumecober=cb.nnumecober
        and cb.nnumeplan=p.nnumeplan
        and cb.csitucober='A'
        and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

          )
          )
) EXCETO_REDE_COBERTURA_CONTRATO
   , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
      FROM hsstitu
      where 1=1
        and nnumetitu in (select distinct cb.nnumetitu
          from hsscobre co, hsscober cb, hsstitu t
          where 1=1
        and cb.nnumetitu=t.nnumetitu
        and co.nnumecober=cb.nnumecober
        and cb.nnumeplan=p.nnumeplan
        and cb.csitucober='A'
        and (t.csitutitu='A' or t.dsitutitu>=sysdate)

          )
) CONTRATO_REDE_COBERTURA
   , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
      FROM hsstitu
      where 1=1
        and nnumetitu in (select distinct cb.nnumetitu
          from hssercob er, hsscober cb, hsstitu t
          where 1=1
        and cb.nnumetitu=t.nnumetitu
        and er.nnumecober=cb.nnumecober
        and cb.nnumeplan=p.nnumeplan
        and cb.csitucober='A'
        and (t.csitutitu='A' or t.dsitutitu>=sysdate)

          )
) CONTRATO_EXCETO_REDE_COBERTURA
    from hssplan p,hssredpl dp, hssusua u
where p.nnumeplan=dp.nnumeplan
  and p.nnumeplan=u.nnumeplan
  and (u.csituusua='A' or dsituusua>=sysdate)

group by p.ccodiplan,p.cdescplan,p.nrgmsplan,csituplan,dp.nnumeredea,p.cabraplan,p.ccobeplan,dp.nnumeplan,p.nnumeplan,p.nnumeclpla
union all
----Plano com beneficiário Cancelado com data Anterior a atual SEM Rede de Atendimento
select 'Sudeste' REGIAO
     ,p.ccodiplan COD_PLANO
     ,p.cdescplan PLANO
     ,p.nnumeplan ID_PLANO
     ,p.nrgmsplan REG_ANS
     ,DECODE(CSITUPLAN,'A','Ativo','C','Cancelado','O','Suspenso Operadora','S','Suspenso ANS') SITUACAO_PLANO
     ,'0' QTD_VIDAS
     ,'' REDE
     ,decode(p.cabraplan,'1','Nacional'
    ,'2','Grupo de estados'
    ,'3','Estadual'
    ,'4','Grupo de municípios'
    ,'5','Municipal') ABRANGÊNCIA_GEOGRAFICA
     ,decode(p.ccobeplan,'01','Ambulatorial (01)'
    ,'02','Hospitalar com obstetrícia (02)'
    ,'03','Hospitalar sem obstetrícia (03)'
    ,'04','Odontológico (04)'
    ,'05','Referência (05)'
    ,'06','Ambulatorial mais Hospitalar com obstetrícia (06)'
    ,'07','Ambulatorial mais Hospitalar sem obstetrícia (07)'
    ,'08','Ambulatorial mais odontológico (08)'
    ,'09','Hospitalar com obstetrícia mais odontológico (09)'
    ,'10','Hospitalar sem obstetrícia mais odontológico (10)'
    ,'11','Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)'
    ,'12','Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)'
    ,'90','Outros (90)'
    ,'91','Outros 1 (91)'
    ,'92','Outros 2 (92)'
    ,'93','Outros 3 (93)') SEGMENTACAO_PLANO
     , (select LISTAGG(cnomeabgmu, ';') WITHIN GROUP (ORDER BY cnomeabgmu)
FROM hssabgmu
where nnumeplan=p.nnumeplan
--group by nnumeplan,p.nnumeplan
    ) AS CIDADES
    , (select cl.cdescclpla from hssclpla cl where cl.nnumeclpla=p.nnumeclpla) CLASSIF_PLANO
                                                 , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hsscobre co, hsscober cb
    where 1=1
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

    )
    )
    ) REDE_COBERTURA_PLANO
    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hsscobre co, hsscober cb
    where 1=1
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is not null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

    )
    )
    ) REDE_COBERTURA_CONTRATO

    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hssercob er, hsscober cb
    where 1=1
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

    )
    )
    ) EXCETO_REDE_COBERTURA_PLANO
    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hssercob er, hsscober cb
    where 1=1
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is not null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

    )
    )
    ) EXCETO_REDE_COBERTURA_CONTRATO
    , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
FROM hsstitu
where 1=1
  and nnumetitu in (select distinct cb.nnumetitu
    from hsscobre co, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu='A' or t.dsitutitu>=sysdate)

    )
    ) CONTRATO_REDE_COBERTURA
    , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
FROM hsstitu
where 1=1
  and nnumetitu in (select distinct cb.nnumetitu
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu='A' or t.dsitutitu>=sysdate)

    )
    ) CONTRATO_EXCETO_REDE_COBERTURA
from hssplan p, hssusua u
where 1=1
  and p.nnumeplan=u.nnumeplan
  and (u.csituusua='C' and u.dsituusua<sysdate)
  and not exists (select nnumeplan from hssredpl where nnumeplan=p.nnumeplan)
  and not exists (
    select 1
    from hssusua us
    where us.nnumeplan = p.nnumeplan
  and (us.csituusua = 'A'
   or us.dsituusua >= sysdate)
    )

group by p.ccodiplan,p.cdescplan,p.nrgmsplan,csituplan,p.cabraplan,p.ccobeplan,p.nnumeplan,p.nnumeclpla
union all
----Plano com beneficiário Ativo ou Cancelamento Futuro SEM Rede de Atendimento
select 'Sudeste' REGIAO
     ,p.ccodiplan COD_PLANO
     ,p.cdescplan PLANO
     ,p.nnumeplan ID_PLANO
     ,p.nrgmsplan REG_ANS
     ,DECODE(CSITUPLAN,'A','Ativo','C','Cancelado','O','Suspenso Operadora','S','Suspenso ANS') SITUACAO_PLANO
     ,to_char(count(u.nnumeusua)) QTD_VIDAS
     ,'' REDE
     ,decode(p.cabraplan,'1','Nacional'
    ,'2','Grupo de estados'
    ,'3','Estadual'
    ,'4','Grupo de municípios'
    ,'5','Municipal') ABRANGÊNCIA_GEOGRAFICA
     ,decode(p.ccobeplan,'01','Ambulatorial (01)'
    ,'02','Hospitalar com obstetrícia (02)'
    ,'03','Hospitalar sem obstetrícia (03)'
    ,'04','Odontológico (04)'
    ,'05','Referência (05)'
    ,'06','Ambulatorial mais Hospitalar com obstetrícia (06)'
    ,'07','Ambulatorial mais Hospitalar sem obstetrícia (07)'
    ,'08','Ambulatorial mais odontológico (08)'
    ,'09','Hospitalar com obstetrícia mais odontológico (09)'
    ,'10','Hospitalar sem obstetrícia mais odontológico (10)'
    ,'11','Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)'
    ,'12','Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)'
    ,'90','Outros (90)'
    ,'91','Outros 1 (91)'
    ,'92','Outros 2 (92)'
    ,'93','Outros 3 (93)') SEGMENTACAO_PLANO
     , (select LISTAGG(cnomeabgmu, ';') WITHIN GROUP (ORDER BY cnomeabgmu)
FROM hssabgmu
where nnumeplan=p.nnumeplan
--group by nnumeplan,p.nnumeplan
    ) AS CIDADES
    , (select cl.cdescclpla from hssclpla cl where cl.nnumeclpla=p.nnumeclpla) CLASSIF_PLANO
                                                 , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hsscobre co, hsscober cb
    where 1=1
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

    )
    )
    ) REDE_COBERTURA_PLANO
    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hsscobre co, hsscober cb
    where 1=1
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is not null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

    )
    )
    ) REDE_COBERTURA_CONTRATO

    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hssercob er, hsscober cb
    where 1=1
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

    )
    )
    ) EXCETO_REDE_COBERTURA_PLANO
    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hssercob er, hsscober cb
    where 1=1
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is not null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

    )
    )
    ) EXCETO_REDE_COBERTURA_CONTRATO
    , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
FROM hsstitu
where 1=1
  and nnumetitu in (select distinct cb.nnumetitu
    from hsscobre co, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu='A' or t.dsitutitu>=sysdate)

    )
    ) CONTRATO_REDE_COBERTURA
    , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
FROM hsstitu
where 1=1
  and nnumetitu in (select distinct cb.nnumetitu
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu='A' or t.dsitutitu>=sysdate)

    )
    ) CONTRATO_EXCETO_REDE_COBERTURA
from hssplan p, hssusua u
where 1=1
  and p.nnumeplan=u.nnumeplan
  and (u.csituusua='A' or dsituusua>=sysdate)
  and not exists (select nnumeplan from hssredpl where nnumeplan=p.nnumeplan)

group by p.ccodiplan,p.cdescplan,p.nrgmsplan,csituplan,p.cabraplan,p.ccobeplan,p.nnumeplan,p.nnumeclpla
union all
----Plano com beneficiário Cancelado com data anterior a atual COM Rede de Atendimento
select 'Sudeste' REGIAO
     ,p.ccodiplan COD_PLANO
     ,p.cdescplan PLANO
     ,dp.nnumeplan ID_PLANO
     ,p.nrgmsplan REG_ANS
     ,DECODE(CSITUPLAN,'A','Ativo','C','Cancelado','O','Suspenso Operadora','S','Suspenso ANS') SITUACAO_PLANO
     ,'0' QTD_VIDAS
     ,retorna_nome_rede_atendimento(dp.nnumeredea) REDE
     ,decode(p.cabraplan,'1','Nacional'
    ,'2','Grupo de estados'
    ,'3','Estadual'
    ,'4','Grupo de municípios'
    ,'5','Municipal') ABRANGÊNCIA_GEOGRAFICA
     ,decode(p.ccobeplan,'01','Ambulatorial (01)'
    ,'02','Hospitalar com obstetrícia (02)'
    ,'03','Hospitalar sem obstetrícia (03)'
    ,'04','Odontológico (04)'
    ,'05','Referência (05)'
    ,'06','Ambulatorial mais Hospitalar com obstetrícia (06)'
    ,'07','Ambulatorial mais Hospitalar sem obstetrícia (07)'
    ,'08','Ambulatorial mais odontológico (08)'
    ,'09','Hospitalar com obstetrícia mais odontológico (09)'
    ,'10','Hospitalar sem obstetrícia mais odontológico (10)'
    ,'11','Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)'
    ,'12','Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)'
    ,'90','Outros (90)'
    ,'91','Outros 1 (91)'
    ,'92','Outros 2 (92)'
    ,'93','Outros 3 (93)') SEGMENTACAO_PLANO
     , (select LISTAGG(cnomeabgmu, ';') WITHIN GROUP (ORDER BY cnomeabgmu)
FROM hssabgmu
where nnumeplan=p.nnumeplan
--group by nnumeplan,p.nnumeplan
    ) AS CIDADES
    , (select cl.cdescclpla from hssclpla cl where cl.nnumeclpla=p.nnumeclpla) CLASSIF_PLANO
                                                 , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hsscobre co, hsscober cb
    where 1=1
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

    )
    )
    ) REDE_COBERTURA_PLANO
    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hsscobre co, hsscober cb
    where 1=1
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is not null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

    )
    )
    ) REDE_COBERTURA_CONTRATO

    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hssercob er, hsscober cb
    where 1=1
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

    )
    )
    ) EXCETO_REDE_COBERTURA_PLANO
    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hssercob er, hsscober cb
    where 1=1
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is not null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

    )
    )
    ) EXCETO_REDE_COBERTURA_CONTRATO
    , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
FROM hsstitu
where 1=1
  and nnumetitu in (select distinct cb.nnumetitu
    from hsscobre co, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu='A' or t.dsitutitu>=sysdate)

    )
    ) CONTRATO_REDE_COBERTURA
    , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
FROM hsstitu
where 1=1
  and nnumetitu in (select distinct cb.nnumetitu
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu='A' or t.dsitutitu>=sysdate)

    )
    ) CONTRATO_EXCETO_REDE_COBERTURA
from hssplan p,hssredpl dp, hssusua u
where p.nnumeplan=dp.nnumeplan
  and p.nnumeplan=u.nnumeplan
  and u.csituusua='C'
  and u.dsituusua<sysdate
  and not exists (
    select 1
    from hssusua us
    where us.nnumeplan = p.nnumeplan
  and (us.csituusua = 'A'
   or us.dsituusua >= sysdate)
    )

group by p.ccodiplan,p.cdescplan,p.nrgmsplan,csituplan,dp.nnumeredea,p.cabraplan,p.ccobeplan,dp.nnumeplan,p.nnumeplan,p.nnumeclpla
union all
----Plano SEM beneficiários COM Rede de Atendimento
select 'Sudeste' REGIAO
     ,p.ccodiplan COD_PLANO
     ,p.cdescplan PLANO
     ,dp.nnumeplan ID_PLANO
     ,p.nrgmsplan REG_ANS
     ,DECODE(CSITUPLAN,'A','Ativo','C','Cancelado','O','Suspenso Operadora','S','Suspenso ANS') SITUACAO_PLANO
     ,'0' QTD_VIDAS
     ,retorna_nome_rede_atendimento(dp.nnumeredea) REDE
     ,decode(p.cabraplan,'1','Nacional'
    ,'2','Grupo de estados'
    ,'3','Estadual'
    ,'4','Grupo de municípios'
    ,'5','Municipal') ABRANGÊNCIA_GEOGRAFICA
     ,decode(p.ccobeplan,'01','Ambulatorial (01)'
    ,'02','Hospitalar com obstetrícia (02)'
    ,'03','Hospitalar sem obstetrícia (03)'
    ,'04','Odontológico (04)'
    ,'05','Referência (05)'
    ,'06','Ambulatorial mais Hospitalar com obstetrícia (06)'
    ,'07','Ambulatorial mais Hospitalar sem obstetrícia (07)'
    ,'08','Ambulatorial mais odontológico (08)'
    ,'09','Hospitalar com obstetrícia mais odontológico (09)'
    ,'10','Hospitalar sem obstetrícia mais odontológico (10)'
    ,'11','Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)'
    ,'12','Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)'
    ,'90','Outros (90)'
    ,'91','Outros 1 (91)'
    ,'92','Outros 2 (92)'
    ,'93','Outros 3 (93)') SEGMENTACAO_PLANO
     , (select LISTAGG(cnomeabgmu, ';') WITHIN GROUP (ORDER BY cnomeabgmu)
FROM hssabgmu
where nnumeplan=p.nnumeplan
--group by nnumeplan,p.nnumeplan
    ) AS CIDADES
    , (select cl.cdescclpla from hssclpla cl where cl.nnumeclpla=p.nnumeclpla) CLASSIF_PLANO
                                                 , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hsscobre co, hsscober cb
    where 1=1
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

    )
    )
    ) REDE_COBERTURA_PLANO
    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hsscobre co, hsscober cb
    where 1=1
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is not null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

    )
    )
    ) REDE_COBERTURA_CONTRATO

    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hssercob er, hsscober cb
    where 1=1
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

    )
    )
    ) EXCETO_REDE_COBERTURA_PLANO
    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hssercob er, hsscober cb
    where 1=1
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is not null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

    )
    )
    ) EXCETO_REDE_COBERTURA_CONTRATO
    , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
FROM hsstitu
where 1=1
  and nnumetitu in (select distinct cb.nnumetitu
    from hsscobre co, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu='A' or t.dsitutitu>=sysdate)

    )
    ) CONTRATO_REDE_COBERTURA
    , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
FROM hsstitu
where 1=1
  and nnumetitu in (select distinct cb.nnumetitu
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu='A' or t.dsitutitu>=sysdate)

    )
    ) CONTRATO_EXCETO_REDE_COBERTURA
from hssplan p,hssredpl dp
where p.nnumeplan=dp.nnumeplan
  and not exists (select nnumeplan from hssusua where nnumeplan=p.nnumeplan)

group by p.ccodiplan,p.cdescplan,p.nrgmsplan,csituplan,dp.nnumeredea,p.cabraplan,p.ccobeplan,dp.nnumeplan,p.nnumeplan,p.nnumeclpla
union all
----Plano SEM beneficiários SEM Rede de Atendimento
select 'Sudeste' REGIAO
     ,p.ccodiplan COD_PLANO
     ,p.cdescplan PLANO
     ,p.nnumeplan ID_PLANO
     ,p.nrgmsplan REG_ANS
     ,DECODE(CSITUPLAN,'A','Ativo','C','Cancelado','O','Suspenso Operadora','S','Suspenso ANS') SITUACAO_PLANO
     ,'0' QTD_VIDAS
     ,'' REDE
     ,decode(p.cabraplan,'1','Nacional'
    ,'2','Grupo de estados'
    ,'3','Estadual'
    ,'4','Grupo de municípios'
    ,'5','Municipal') ABRANGÊNCIA_GEOGRAFICA
     ,decode(p.ccobeplan,'01','Ambulatorial (01)'
    ,'02','Hospitalar com obstetrícia (02)'
    ,'03','Hospitalar sem obstetrícia (03)'
    ,'04','Odontológico (04)'
    ,'05','Referência (05)'
    ,'06','Ambulatorial mais Hospitalar com obstetrícia (06)'
    ,'07','Ambulatorial mais Hospitalar sem obstetrícia (07)'
    ,'08','Ambulatorial mais odontológico (08)'
    ,'09','Hospitalar com obstetrícia mais odontológico (09)'
    ,'10','Hospitalar sem obstetrícia mais odontológico (10)'
    ,'11','Ambulatorial mais hospitalar com obstetrícia mais odontológico (11)'
    ,'12','Ambulatorial mais hospitalar sem obstetrícia mais odontológico (12)'
    ,'90','Outros (90)'
    ,'91','Outros 1 (91)'
    ,'92','Outros 2 (92)'
    ,'93','Outros 3 (93)') SEGMENTACAO_PLANO
     , (select LISTAGG(cnomeabgmu, ';') WITHIN GROUP (ORDER BY cnomeabgmu)
FROM hssabgmu
where nnumeplan=p.nnumeplan
--group by nnumeplan,p.nnumeplan
    ) AS CIDADES
    , (select cl.cdescclpla from hssclpla cl where cl.nnumeclpla=p.nnumeclpla) CLASSIF_PLANO
                                                 , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hsscobre co, hsscober cb
    where 1=1
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

    )
    )
    ) REDE_COBERTURA_PLANO
    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hsscobre co, hsscober cb
    where 1=1
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is not null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate)

    )
    )
    ) REDE_COBERTURA_CONTRATO

    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hssercob er, hsscober cb
    where 1=1
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

    )
    )
    ) EXCETO_REDE_COBERTURA_PLANO
    , (select distinct LISTAGG(cnomeredea, ';') WITHIN GROUP (ORDER BY cnomeredea)
FROM hssredea
where 1=1
  and nnumeredea in (select distinct nnumeredea
    from hssercob er, hsscober cb
    where 1=1
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and cb.nnumetitu is not null
  and cb.nnumecober not in (select distinct cb.nnumecober   ---Não lista cobertura de contratos cancelados ou não Ativo
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu<>'A' or t.dsitutitu<sysdate )

    )
    )
    ) EXCETO_REDE_COBERTURA_CONTRATO
    , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
FROM hsstitu
where 1=1
  and nnumetitu in (select distinct cb.nnumetitu
    from hsscobre co, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and co.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu='A' or t.dsitutitu>=sysdate)

    )
    ) CONTRATO_REDE_COBERTURA
    , (select distinct LISTAGG(ccodititu, ';') WITHIN GROUP (ORDER BY ccodititu)
FROM hsstitu
where 1=1
  and nnumetitu in (select distinct cb.nnumetitu
    from hssercob er, hsscober cb, hsstitu t
    where 1=1
  and cb.nnumetitu=t.nnumetitu
  and er.nnumecober=cb.nnumecober
  and cb.nnumeplan=p.nnumeplan
  and cb.csitucober='A'
  and (t.csitutitu='A' or t.dsitutitu>=sysdate)

    )
    ) CONTRATO_EXCETO_REDE_COBERTURA
from hssplan p
where 1=1
  and not exists (select nnumeplan from hssusua where nnumeplan=p.nnumeplan)
  and not exists (select nnumeplan from hssredpl where nnumeplan=p.nnumeplan)

group by p.ccodiplan,p.cdescplan,p.nrgmsplan,csituplan,p.cabraplan,p.ccobeplan,p.nnumeplan,p.nnumeclpla

    )
    V
WHERE 1=1
  AND V.COD_PLANO = :COD_PLANO
  and V.PLANO = :PLANO
  and  V.REG_ANS = :REG_ANS
order by 2,7



--FILTROS

--CODIGO PLANO

select distinct p.ccodiplan,p.ccodiplan
from hssplan p
where p.nrgmsplan is not null
order by 2


--PLANO

SELECT P.CDESCPLAN, P.CDESCPLAN
FROM HSSPLAN P ORDER BY 2


-- REGISTRO ANS

select distinct p.nrgmsplan,p.nrgmsplan
from hssplan p
where p.nrgmsplan is not null
order by 2

