--DECLARE @ClaimHeaderSSS INT = 2;
--DECLARE @ClaimHeaderSSSPA INT = 3;
--DECLARE @ClaimCompensate INT = 4;
--DECLARE @ClaimHeaderPA30 INT = 5;  

    SELECT TOP(1000) h.Product_id Product_id_SSS
    FROM SSS.dbo.DB_ClaimHeader h
    WHERE  h.Product_id IS NOT NULL
    Group By h.Product_id

    --SELECT TOP(6000) h.Product_id Product_id_SSSPA
    --FROM SSSPA.dbo.DB_ClaimHeader h
    --WHERE  h.Product_id IS NOT NULL
    --Group By h.Product_id
    
    --SELECT TOP(100)
    --  h.ClaimHeaderGroup_id     AS ClaimHeaderGroupCodeInDB
    --  ,CAST(v.Pay_Total AS DECIMAL(16,2))  AS TotalAmount
    --  ,v.PaySS_Total       AS TotalAmountSS
    --  ,ins.Organize_ID      AS InsuranceCompanyId
    --  ,h.Code         AS ClaimHeaderCodeInDB
    --  ,IIF(h.Product_id = 'P30',h.Product_id,'1000') AS ProductGroup
    --  ,cus.InsuredPolicy_no     AS PolicyNo
    --FROM SSS.dbo.DB_ClaimHeader h
    -- LEFT JOIN SSS.dbo.DB_ClaimVoucher v
    --  ON h.Code = v.Code
    -- LEFT JOIN DataCenterV1.Organize.Organize ins
    --  ON h.InsuranceCompany_id = ins.OrganizeCode
    -- LEFT JOIN sss.dbo.MT_ClaimType ct
    --  ON h.ClaimAdmitType_id = ct.Code
    -- LEFT JOIN sss.dbo.DB_Customer  cus
    --  ON h.App_id = cus.App_id
    --WHERE h.Product_id = 'P150'

    --SELECT top(1000)
    --  hg.Code        AS ClaimHeaderGroupCodeInDB
    --  ,CAST(h.Amount_Pay AS DECIMAL(16,2)) AS TotalAmount
    --  ,h.PaySS_Total       AS TotalAmountSS
    --  ,ins.Organize_ID      AS InsuranceCompanyId
    --  ,h.Code         AS ClaimHeaderCodeInDB
    --  ,'2000'         AS ProductGroup
    --  ,ctp.Detail        AS PolicyNo
    --FROM SSSPA.dbo.DB_ClaimHeaderGroup AS hg
    -- LEFT JOIN SSSPA.dbo.DB_ClaimHeader h
    --  ON hg.Code = h.ClaimheaderGroup_id
    -- LEFT JOIN DataCenterV1.Organize.Organize AS ins
    --  ON hg.InsuranceCompany_id = ins.OrganizeCode
    -- LEFT JOIN SSSPA.dbo.DB_CustomerDetail AS ctd
    --  ON h.CustomerDetail_id = ctd.Code
    -- LEFT JOIN SSSPA.dbo.DB_Customer AS cus
    --  ON ctd.Application_id = cus.App_id AND cus.Status_id <> '3090' --ไม่ใช่ยกเลิกกรมธรรม์
    -- LEFT JOIN SSSPA.dbo.DB_CustomerPolicy  AS ctp
    --  ON cus.App_id  = ctp.App_id AND PolicyType_id = '9601' --เป็นเลขกรมธรรม์ ปกติ
    --WHERE h.Product_id = 'P150'