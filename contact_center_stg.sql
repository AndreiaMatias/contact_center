
--Creates staging table
CREATE OR REPLACE TABLE contact_center.stg_contact_center_data
AS
WITH
  correct_column_names AS (
    -- Corrects the column names for postal_code and city, adds the information tenure known for tenures that are not null or are different from 0
    SELECT
      Touchpoint_ID,
      City AS Postal_Code,
      NULLIF(Postal_Code, "NA") AS City,  -- replaces "NA" with NULL
      contact_center.clean_text_basic(NULLIF(Zone, "NA")) AS Zone,  -- replaces "NA" with NULL
      Tenure_of_client,
      CASE
        WHEN Tenure_of_client IS NULL OR Tenure_of_client = 0 THEN 0
        ELSE 1
        END AS tenure_known,
      REPLACE(Type_of_Contract___Cat, "ELECTRICITY+SERVICE", "ELEC+SERV")
        AS Type_of_Contract___Cat,
      contact_center.normalize_service(
        contact_center.clean_text_basic(Type_of_Service)) AS Type_of_Service,
      contact_center.clean_text_basic(Type_of_Service___Cat)
        AS Type_of_Service___Cat,
      contact_center.clean_text_basic(Product) AS Product,
      Type_of_Tariff,
      Electric_power,
      contact_center.clean_text_basic(Operation_Level_1) AS Operation_Level_1,
      contact_center.clean_text_basic(Operation_Level_2) AS Operation_Level_2,
      contact_center.clean_text_basic(Operation_Level_3) AS Operation_Level_3,
      CAST(
        CONCAT(
          "20",
          EXTRACT(DAY FROM Contact_Start_Date),
          "-",
          EXTRACT(MONTH FROM Contact_Start_Date),
          "-",
          EXTRACT(YEAR FROM Contact_Start_Date),
          " ",
          EXTRACT(TIME FROM Contact_Start_Date))
        AS TIMESTAMP) AS Contact_Start_Date,
      CAST(
        CONCAT(
          "20",
          EXTRACT(DAY FROM Contact_Closing_Date),
          "-",
          EXTRACT(MONTH FROM Contact_Closing_Date),
          "-",
          EXTRACT(YEAR FROM Contact_Closing_Date),
          " ",
          EXTRACT(TIME FROM Contact_Closing_Date))
        AS TIMESTAMP) AS Contact_Closing_Date,
      UPPER(Contact_Method) AS Contact_Method,
      Creation_Date,
      Response_Date,
      Relapse,
      Contact_escalated,
      UPPER(Alert_Type_Generated) AS Alert_Type_Generated,
      Likelihood_To_Recommend,
      Overall_Satisfaction,
      OSAT_with_Operator,
      Overall_Effort,
      CC_Problem_Resolved,
      Call_Center_wait_time,
      Call_Center_duration_of_the_call,
      Call_Center_OSat_with_operator,
      Call_Center_operator_knowledge,
      Call_Center_clarity_of_the_information,
      Call_Center_operator_empathy,
      Call_Center_not_resolved_reason__required_information,
      Call_Center_not_resolved_reason__security_protocol,
      Call_Center_not_resolved_reason__line_cut,
      Call_Center_not_resolved_reason__other,
      UPPER(Customer_Next_Steps) AS Customer_Next_Steps,
      UPPER(Support_Required_From) AS Support_Required_From,
      Alert_Open_Date___Time,
      Alert_Closed_Date___Time,
      UPPER(Contact_Resolution) AS Contact_Resolution,
      UPPER(Closing_The_Loop_Procedure) Closing_The_Loop_Procedure,
      Alert_Assigned_Date_and_Time,
      UPPER(Current_status_of_alert) AS Current_status_of_alert,
      Contact_Closing_Area,
      COALESCE(Client_No_Client___Cat, 'UNKNOWN') AS Client_No_Client___Cat,
      UPPER(Mean_of_answer) AS Mean_of_answer
    FROM `cursoanalytics-479714.contact_center.raw_contact_center_data` r
  ),
  reliable_postal_codes AS (
    SELECT DISTINCT postal_code, COUNT(DISTINCT zone)
    FROM correct_column_names
    WHERE zone IS NOT NULL
    GROUP BY postal_code
    HAVING COUNT(DISTINCT ZONE) = 1
  ),
  zone_mapping AS (
    SELECT DISTINCT c.postal_code, c.zone
    FROM correct_column_names c
    INNER JOIN reliable_postal_codes r
      ON c.Postal_Code = r.postal_code
    WHERE zone IS NOT NULL
  ),
  enriched_base AS (
    SELECT
      Touchpoint_ID,
      c.Postal_Code,
      COALESCE(c.Zone, z.zone) AS Zone,  -- replaces null with the mapped zone
      Tenure_of_client,
      tenure_known,
      Type_of_Contract___Cat,
      contact_center.clean_service(Type_of_Service) AS Type_of_Service,
      Type_of_Service___Cat,
      Product,
      CASE
        WHEN
          REGEXP_CONTAINS(Type_of_Service, r'\bAAS\b')
          OR REGEXP_CONTAINS(Type_of_Service, r'ASSISTENCIA|MANUTENCAO|REVISAO')
          THEN 'POS VENDA'
        ELSE 'VENDA INSTALACAO'
        END AS Service_Phase,
      CASE
        WHEN REGEXP_CONTAINS(Type_of_Service, r'\bFSM\b')
          THEN 'FIELD'
        ELSE 'NON FIELD'
        END AS Delivery_Type,
      CASE
        WHEN REGEXP_CONTAINS(Type_of_Service, r'NEGOCIOS|B2B|PACKNEGOCIOS')
          THEN 'B2B'
        ELSE 'B2C'
        END AS Customer_Type,
      CASE
        WHEN REGEXP_CONTAINS(Type_of_Service, r'ONESHOT')
          THEN 'ONE SHOT'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'60M|MENS|RENOVACAO')
          THEN 'RECURRING'
        ELSE 'UNKNOWN'
        END AS Billing_Type,
      CASE 
        WHEN REGEXP_CONTAINS(Type_of_Service, r'COMUNIDADE SOLAR')
          THEN 'COMUNIDADE_SOLAR'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'SOLAR')
          THEN 'SOLAR'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'RE:DY')
          THEN 'RE:DY'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'FUNCIONA')
          THEN 'FUNCIONA'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'PACK')
          THEN 'PACK'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'CEME|WALLBOX|MOBILIDADE')
          THEN 'MOBILIDADE_ELETRICA'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'SAUDE|ESTOMATOLOGIA')
          THEN 'SAUDE'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'CERTIFICACAO|CERTGAS')
          THEN 'CERTIFICACAO'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'ASSISTENCIA TECNICA|MANUTENCAO|REVISAO|TRAB')
          THEN 'ASSISTENCIA_TECNICA'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'FATURA')
          THEN 'FATURACAO'
        WHEN REGEXP_CONTAINS(Type_of_Service, r'ENERGIA')
          THEN 'ENERGIA'
        ELSE 'OTHER'
        END AS Product_Category,
      Type_of_Tariff,
      Electric_power,
      REPLACE(REPLACE(Operation_Level_1, "PEDIDO_INFORMACAO", "PEDIDO DE INFORMACAO"), "PEDIDO_OPERACAO", "PEDIDO DE OPERACAO") AS Operation_Level_1,
      Operation_Level_2,
      contact_center.clean_operation_level(Operation_Level_3) AS Operation_Level_3,
      Contact_Start_Date,
      Contact_Closing_Date,
      Contact_Method,
      Creation_Date,
      Response_Date,
      Relapse,
      Contact_escalated,
      Alert_Type_Generated,
      Likelihood_To_Recommend,
      Overall_Satisfaction,
      OSAT_with_Operator,
      Overall_Effort,
      CC_Problem_Resolved,
      Call_Center_wait_time,
      Call_Center_duration_of_the_call,
      Call_Center_OSat_with_operator,
      Call_Center_operator_knowledge,
      Call_Center_clarity_of_the_information,
      Call_Center_operator_empathy,
      Call_Center_not_resolved_reason__required_information,
      Call_Center_not_resolved_reason__security_protocol,
      Call_Center_not_resolved_reason__line_cut,
      Call_Center_not_resolved_reason__other,
      Customer_Next_Steps,
      Support_Required_From,
      Alert_Open_Date___Time,
      Alert_Closed_Date___Time,
      Contact_Resolution,
      Closing_The_Loop_Procedure,
      Alert_Assigned_Date_and_Time,
      Current_status_of_alert,
      Contact_Closing_Area,
      Client_No_Client___Cat,
      Mean_of_answer
    FROM correct_column_names c
    LEFT JOIN zone_mapping z
      ON c.Postal_Code = z.postal_code
  )
SELECT
  Touchpoint_ID,
  Postal_Code,
  Zone,
  Tenure_of_client,
  tenure_known,
  Type_of_Contract___Cat,
  CASE
    WHEN
      CONTAINS_SUBSTR(Type_of_Service, "CEME")
      OR CONTAINS_SUBSTR(Type_of_Service, "SOLAR EDP")
      THEN SPLIT(Type_of_Service, " - ")[OFFSET(0)]
    ELSE Type_of_Service
    END AS Type_of_Service,
  Type_of_Service___Cat,
  Product,
  Service_Phase,
  Delivery_Type,
  Customer_Type,
  Billing_Type,
  Product_Category,
  Type_of_Tariff,
  Electric_power,
  Operation_Level_1,
  Operation_Level_2,
  CASE WHEN Operation_Level_2 = 'GESTAO DO(S) CONTRATO(S) EDP C' THEN 'GESTAO DE CONTRATOS' 
    WHEN Operation_Level_2 = 'ADESAO A EDP C' THEN 'ADESAO' ELSE Operation_Level_2 END AS Operation_Level_2_clean,
  CASE
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRAT") AND CONTAINS_SUBSTR(Operation_Level_3, "ALTERACAO") THEN "CONTRATO - ALTERACAO"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRAT") AND CONTAINS_SUBSTR(Operation_Level_3, "2ª VIA") THEN "CONTRATO - 2ª VIA - DOCUMENTO"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRAT") AND CONTAINS_SUBSTR(Operation_Level_3, "BURLAS") THEN "FRAUDE - TENTATIVA - CONTRATO"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRAT") AND CONTAINS_SUBSTR(Operation_Level_3, "LEGITIMIDADE") THEN "CONTRATO - LEGITIMIDADE"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRAT") AND CONTAINS_SUBSTR(Operation_Level_3, "RENOVACAO") THEN "CONTRATO - RENOVACAO"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRAT") AND CONTAINS_SUBSTR(Operation_Level_3, "ENERGIA") THEN "CONTRATO - ADESAO - ENERGIA"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRAT") AND CONTAINS_SUBSTR(Operation_Level_3, "SERVICO") THEN "CONTRATO - ADESAO - SERVICOS"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRAT") AND CONTAINS_SUBSTR(Operation_Level_3, "NOVO") THEN "CONTRATO - ADESAO - NOVO"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "RESCISAO CONTRATO OBRAS") THEN "CONTRATO - RESCISAO - OBRA"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRATO DE OBRAS") THEN "CONTRATO - OBRA"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRAT") AND CONTAINS_SUBSTR(Operation_Level_3, "DL24") THEN "CONTRATO - REENVIO - DL24"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "CONTRAT") AND CONTAINS_SUBSTR(Operation_Level_3, "OUTRAS") THEN "CONTRATO - OUTRAS ALTERACOES"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "FATURA") AND CONTAINS_SUBSTR(Operation_Level_3, "ATRASO") THEN "FATURACAO - ATRASO - EMISSAO"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "FATURA") AND CONTAINS_SUBSTR(Operation_Level_3, "2ª VIA") THEN "FATURACAO - 2ª VIA - FATURA"
    WHEN CONTAINS_SUBSTR(Operation_Level_3, "FATURA") AND CONTAINS_SUBSTR(Operation_Level_3, "ALTERAR DADOS") THEN "FATURACAO - ALTERACAO - DADOS"
    WHEN Operation_Level_3 = "ALTERAR DATA DE FATURACAO" THEN "FATURACAO - ALTERACAO - DATA"
    WHEN Operation_Level_3 = "DADOS DE FATURACAO" THEN "FATURACAO - DADOS"
    WHEN Operation_Level_3 = "DATA DO CICLO DE FATURACAO" THEN "FATURACAO - CICLO - GERAL"
    WHEN Operation_Level_3 = "FATURA" THEN "FATURACAO - GERAL"
    WHEN Operation_Level_3 = "FATURA ELETRONICA - ADESAO" THEN "FATURACAO - DIGITAL - ADESAO"
    WHEN Operation_Level_3 = "FATURA ELETRONICA - CANCELAMENTO" THEN "FATURACAO - DIGITAL - CANCELAMENTO"
    WHEN Operation_Level_3 = "FATURACAO > 6 MESES" THEN "FATURACAO - PERIODO - >6 MESES"
    WHEN Operation_Level_3 = "FATURACAO DE CORTE/RELIGACAO DE ENERGIA" THEN "FATURACAO - CORTE/RELIGACAO"
    WHEN Operation_Level_3 = "FATURACAO DE SERVICOS" THEN "FATURACAO - SERVICOS"
    WHEN Operation_Level_3 = "FATURAS DE PENALIZACAO" THEN "FATURACAO - PENALIZACAO"
    WHEN Operation_Level_3 = "LEITURAS NA FATURA" THEN "FATURACAO - LEITURAS"
    WHEN Operation_Level_3 = "CORRECAO DE FATURAS: DADOS COMERCIAIS" THEN "FATURACAO - CORRECAO - DADOS COMERCIAIS"
    WHEN Operation_Level_3 = "CORRECAO DE FATURAS: LEITURAS/CONSUMOS" THEN "FATURACAO - CORRECAO - LEITURAS/CONSUMO"
    WHEN Operation_Level_3 = "2ª VIA CARTAO" THEN "CARTAO - 2ª VIA"
    WHEN Operation_Level_3 = "ATIVAR CARTAO MOBILIDADE ESTRADA" THEN "CARTAO - MOBILIDADE ESTRADA - ATIVAR"
    WHEN Operation_Level_3 = "CANCELAR CARTAO MOBILIDADE ESTRADA" THEN "CARTAO - MOBILIDADE ESTRADA - CANCELAR"
    WHEN Operation_Level_3 = "ENVIO CARTAO MOBILIDADE ESTRADA" THEN "CARTAO - MOBILIDADE ESTRADA - ENVIO"
    WHEN Operation_Level_3 = "AGENDAMENTO VISITA TECNICA" THEN "VISITA TECNICA - AGENDAMENTO"
    WHEN Operation_Level_3 = "ATRASO VISITA TECNICA" THEN "VISITA TECNICA - ATRASO"
    WHEN Operation_Level_3 = "CANCELAMENTO VISITA TECNICA" THEN "VISITA TECNICA - CANCELAMENTO"
    WHEN Operation_Level_3 = "CONFIRMACAO DATA/HORA DE VISITA" THEN "VISITA TECNICA - DATA/HORA - CONFIRMACAO"
    WHEN Operation_Level_3 = "INSATISFACAO COM VISITA TECNICA" THEN "VISITA TECNICA - INSATISFACAO"
    WHEN Operation_Level_3 = "REAGENDAMENTO DE VISITA TECNICA" THEN "VISITA TECNICA - REAGENDAMENTO"
    WHEN Operation_Level_3 = "VISITAS TECNICAS" THEN "VISITA TECNICA - GERAL"
    WHEN Operation_Level_3 = "ACORDO DE PAGAMENTO" THEN "PAGAMENTOS - ACORDO - GERAL"
    WHEN Operation_Level_3 = "ACORDO DE PAGAMENTO - CE - RECONHE DE DIVIDA" THEN "PAGAMENTOS - ACORDO - RECONHECIMENTO DIVIDA CE"
    WHEN Operation_Level_3 = "ACORDO DE PAGAMENTO - SUBSCRICAO" THEN "PAGAMENTOS - ACORDO - SUBSCRICAO"
    WHEN Operation_Level_3 = "ACORDO DE PAGAMENTO - TERMOS" THEN "PAGAMENTOS - ACORDO - TERMOS"
    WHEN Operation_Level_3 = "ACORDO DE PAGAMENTO AUTOMATICO" THEN "PAGAMENTOS - PLANO AUTOMATICO - ADESAO"
    WHEN Operation_Level_3 = "PLANO DE PAGAMENTO AUTOMATICO" THEN "PLANO AUTOMATICO - GERAL"
    WHEN Operation_Level_3 = "PLANO DE PAGAMENTO AUTOMATICO – CANCELAMENTO" THEN "PAGAMENTOS - PLANO AUTOMATICO - CANCELAMENTO"
    WHEN Operation_Level_3 = "PAGAMENTO EM PRESTACOES" THEN "PAGAMENTOS - PRESTACOES - GERAL"
    WHEN Operation_Level_3 = "PAGAMENTO MB WAY/MB" THEN "PAGAMENTOS - METODOS - MBWAY_MB"
    WHEN Operation_Level_3 = "REFERENCIA EXPRESSO" THEN "PAGAMENTOS - REFERENCIAS - EXPRESSO"
    WHEN Operation_Level_3 = "DADOS DE PAGAMENTO" THEN "PAGAMENTOS - DADOS - ALTERACAO"
    WHEN Operation_Level_3 = "ENVIO DE CHEQUE/TRANSFERENCIA BANCARIA" THEN "PAGAMENTOS - METODOS - CHEQUE_TRANSFERENCIA"
    WHEN Operation_Level_3 = "JUROS DE MORA" THEN "PAGAMENTOS - JUROS - MORA"
    WHEN Operation_Level_3 = "REEMBOLSO" THEN "PAGAMENTOS - REEMBOLSO - GERAL"
    WHEN Operation_Level_3 = "REEMBOLSO DE CREDITOS – CAMPANHA" THEN "PAGAMENTOS - REEMBOLSO - CAMPANHA"
    WHEN Operation_Level_3 = "ALTERACAO NOME/NIF" THEN "CLIENTE - DADOS - NOME_NIF"
    WHEN Operation_Level_3 = "ALTERACAO DE BENEFICIARIOS" THEN "CLIENTE - DADOS - BENEFICIARIOS"
    WHEN Operation_Level_3 = "ALTERACAO MORADA LOCAL DE CONSUMO" THEN "CLIENTE - MORADA - LOCAL_CONSUMO"
    WHEN Operation_Level_3 = "ALTERACAO DE TITULARIDADE INDEVIDA" THEN "CLIENTE - TITULARIDADE - INDEVIDA"
    WHEN Operation_Level_3 = "MUDANCA DE TITULARIDADE" THEN "CLIENTE - TITULARIDADE - ALTERACAO"
    WHEN Operation_Level_3 = "VALIDACAO DE INTERLOCUTOR" THEN "CLIENTE - VALIDACAO - INTERLOCUTOR"
    WHEN Operation_Level_3 = "MOVIMENTOS/DADOS CONTA CORRENTE" THEN "CLIENTE - CONTA CORRENTE - MOVIMENTOS"
    WHEN Operation_Level_3 = "CONTA CORRENTE" THEN "CLIENTE - CONTA CORRENTE - GERAL"
    WHEN Operation_Level_3 = "PEDIDO EXTRATO DE CONTA" THEN "CLIENTE - CONTA CORRENTE - EXTRATO"
    WHEN Operation_Level_3 = "AVARIAS" THEN "AVARIAS - GERAL"
    WHEN Operation_Level_3 = "VERIFICACAO DE CONTADOR" THEN "CONTADOR - VERIFICACAO"
    WHEN Operation_Level_3 = "VERIFICACAO CONTADOR/OUTROS ASSUNTOS TECNICOS" THEN "CONTADOR - OUTROS"
    WHEN Operation_Level_3 = "DADOS TECNICOS/QUALIDADE DE SERVICO" THEN "DADOS TECNICOS - QUALIDADE - SERVICO"
    WHEN Operation_Level_3 = "PREJUIZOS - FALHA DE ENERGIA" THEN "FALHA ENERGIA - PREJUIZOS"
    WHEN Operation_Level_3 = "ANALISE DE CONSUMOS" THEN "CONSUMO - ANALISE - GERAL"
    WHEN Operation_Level_3 = "CONSUMOS - ENERGIA ATIVA" THEN "CONSUMO - ENERGIA ATIVA"
    WHEN Operation_Level_3 = "CONSUMOS - REDES" THEN "CONSUMO - REDES"
    WHEN Operation_Level_3 = "PERIODICIDADE E REGISTO DE LEITURAS" THEN "CONSUMO - LEITURAS - PERIODICIDADE"
    WHEN Operation_Level_3 = "COMUNICACAO DE LEITURAS" THEN "CONSUMO - LEITURAS - COMUNICACAO"
    WHEN Operation_Level_3 = "ALTERACAO DE LEITURA" THEN "CONSUMO - LEITURAS - ALTERACAO"
    WHEN Operation_Level_3 = "MUDANCA DE OFERTA" THEN "COMERCIAL - OFERTA - ALTERACAO"
    WHEN Operation_Level_3 = "CAMPANHAS COMERCIAIS" THEN "COMERCIAL - CAMPANHAS - GERAL"
    WHEN Operation_Level_3 = "DESCONTOS" THEN "COMERCIAL - DESCONTOS - GERAL"
    WHEN Operation_Level_3 = "OFERTA E TARIFAS EDP C" THEN "COMERCIAL - TARIFAS - EDP_C"
    WHEN Operation_Level_3 = "TARIFA SOCIAL" THEN "COMERCIAL - TARIFAS - SOCIAL"
    WHEN Operation_Level_3 = "TARIFA EM CONDICOES DE PRECO REGULADO" THEN "COMERCIAL - TARIFAS - REGULADO"
    WHEN Operation_Level_3 = "INEXISTENCIA TARIFA EM CONDICOES DE PRECO REGULADO" THEN "COMERCIAL - TARIFAS - REGULADO_INEXISTENTE"
    WHEN Operation_Level_3 = "APLICACAO MOVEL" THEN "DIGITAL - APP - GERAL"
    WHEN Operation_Level_3 = "AREA DE CLIENTE" THEN "DIGITAL - AREA CLIENTE - GERAL"
    WHEN Operation_Level_3 = "AREA DE CLIENTE - DIFICULDADES NO ACESSO" THEN "DIGITAL - AREA CLIENTE - ACESSO"
    WHEN Operation_Level_3 = "COMUNICACAO ELETRONICA" THEN "DIGITAL - COMUNICACAO - ELETRONICA"
    WHEN Operation_Level_3 = "BURLAS - TENTATIVA PAGAMENTO" THEN "FRAUDE - TENTATIVA PAGAMENTO"
    WHEN Operation_Level_3 = "BURLAS - TENTATIVA RECOLHA DADOS" THEN "FRAUDE - TENTATIVA RECOLHA DADOS"
    ELSE Operation_Level_3
  END AS Operation_Level_3,
  Contact_Start_Date,
  Contact_Closing_Date,
  DATETIME_DIFF(Contact_Closing_Date, Contact_Start_Date, MINUTE) AS HT,
  Contact_Method,
  Creation_Date,
  EXTRACT(DATE FROM Creation_Date) AS Date,
  Response_Date,
  DATETIME_DIFF(Response_Date, Creation_Date, DAY) AS HT_response,
  Relapse,
  CASE 
    WHEN Contact_escalated = 'INMEDIATE' THEN 'IMMEDIATE'
    WHEN Contact_escalated = 'SCALED' THEN 'ESCALATED'
    ELSE Contact_escalated END AS Contact_escalated,
  Alert_Type_Generated,
  Likelihood_To_Recommend,
  Overall_Satisfaction,
  OSAT_with_Operator,
  Overall_Effort,
  CASE 
    WHEN CC_Problem_Resolved = True THEN 'YES'
    WHEN CC_Problem_Resolved = False THEN 'NO'
    ELSE "NO ANSWER" END AS CC_Problem_Resolved,
  Call_Center_wait_time,
  Call_Center_duration_of_the_call,
  Call_Center_OSat_with_operator,
  Call_Center_operator_knowledge,
  Call_Center_clarity_of_the_information,
  Call_Center_operator_empathy,
  Call_Center_not_resolved_reason__required_information,
  Call_Center_not_resolved_reason__security_protocol,
  Call_Center_not_resolved_reason__line_cut,
  Call_Center_not_resolved_reason__other,
  Customer_Next_Steps,
  Support_Required_From,
  Alert_Open_Date___Time,
  Alert_Closed_Date___Time,
  Contact_Resolution,
  Closing_The_Loop_Procedure,
  Alert_Assigned_Date_and_Time,
  Current_status_of_alert,
  Contact_Closing_Area,
  CASE WHEN Client_No_Client___Cat = 'CLI' THEN 'CLIENT'
    WHEN  Client_No_Client___Cat = 'NO CLI'THEN 'NO CLIENT'
    ELSE 'UNKNOWN' END AS Is_Client,
  Mean_of_answer
FROM enriched_base;

