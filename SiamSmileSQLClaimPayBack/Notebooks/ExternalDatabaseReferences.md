# External database references in ClaimPayBack notebooks

Source: `ClaimPayBack_1_12_7.ipynb`. This inventory scans stored procedure definitions in notebook code cells, including backup/versioned procedures. Local `ClaimPayBack` references are excluded. It lists database names in three-part object references; it does not infer linked-server routing or runtime dynamic SQL.

Found **104 distinct stored procedures** with references to external databases.

## Summary

| Database | Stored procedures referencing it |
|---|---:|
| `ClaimMiscellaneous` | 37 |
| `ClaimOnlineV2` | 17 |
| `DataCenterV1` | 59 |
| `ISC_DataCenter` | 3 |
| `ISC_SmileDoc` | 17 |
| `S3Uploader` | 1 |
| `SSS` | 71 |
| `SSSPA` | 48 |
| `uat` | 1 |
| `uatclaimmisc` | 4 |

## Procedure mapping

| Stored procedure | External databases referenced |
|---|---|
| `Claim.usp_ClaimHeaderGroupDetail_SelectV1` | `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimHeaderGroupDetail_SelectV2` | `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimHeaderGroupDetail_SelectV4` | `ClaimMiscellaneous`, `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimHeaderGroupDetail_SelectV4_Backup_20251106` | `ClaimMiscellaneous`, `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimHeaderGroupDetail_SelectV4_Backup_20260212` | `ClaimMiscellaneous`, `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimHeaderGroupDetail_SelectV4_Backup_20260525` | `ClaimMiscellaneous`, `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimHeaderGroupDetail_SelectV5` | `ClaimMiscellaneous`, `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimHeaderGroupItem_Select` | `ClaimMiscellaneous`, `SSS`, `SSSPA`, `uatclaimmisc` |
| `Claim.usp_ClaimPayBackDetail_InsertV1` | `DataCenterV1`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimPayBackDetail_InsertV2` | `DataCenterV1`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimPayBackDetail_InsertV3` | `ClaimOnlineV2`, `DataCenterV1`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimPayBackDetail_InsertV4` | `ClaimMiscellaneous`, `ClaimOnlineV2`, `DataCenterV1`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimPayBackDetail_InsertV4_Backup_20251106` | `ClaimMiscellaneous`, `ClaimOnlineV2`, `DataCenterV1`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimPayBackDetail_InsertV4_BackUp_20251127` | `ClaimOnlineV2`, `DataCenterV1`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimPayBackDetail_InsertV4_BackUp_20260212` | `ClaimMiscellaneous`, `ClaimOnlineV2`, `DataCenterV1`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimPayBackDetail_InsertV4_BackUp_20260525` | `ClaimMiscellaneous`, `ClaimOnlineV2`, `DataCenterV1`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimPayBackDetail_InsertV5` | `ClaimMiscellaneous`, `ClaimOnlineV2`, `DataCenterV1`, `SSS`, `SSSPA` |
| `Claim.usp_ClaimPayBackDetail_Update` | `ClaimOnlineV2` |
| `Claim.usp_ClaimType_Select` | `SSS` |
| `Claim.usp_Out2ApproveMonitor_Select` | `SSS` |
| `Datacenter.usp_Branch_Select` | `DataCenterV1` |
| `Datacenter.usp_GetEmployeesByBranch_Select` | `DataCenterV1` |
| `Datacenter.usp_OrganizeInsurance_Select` | `DataCenterV1` |
| `Datacenter.usp_OrganizeInsuranceForGenerateGroup_Select` | `DataCenterV1`, `SSS` |
| `Datacenter.usp_ProductGroup_Select` | `DataCenterV1` |
| `dbo.usp_BillingClaimMiscExport_Select` | `ClaimMiscellaneous` |
| `dbo.usp_BillingClaimMiscHomeExport_Select` | `ClaimMiscellaneous` |
| `dbo.usp_BillingClaimMiscMotorExport_Select` | `ClaimMiscellaneous` |
| `dbo.usp_BillingClaimMiscPersonExport_Select` | `ClaimMiscellaneous` |
| `dbo.usp_BillingExportDetails_Select` | `SSS` |
| `dbo.usp_BillingPAExportDetail_Select` | `SSSPA` |
| `dbo.usp_BillingRequest_ClaimMisc_Insert` | `ClaimMiscellaneous`, `DataCenterV1`, `SSS` |
| `dbo.usp_BillingRequest_Insert_V3` | `ClaimMiscellaneous` |
| `dbo.usp_BillingRequest_Sub01_Insert` | `DataCenterV1`, `SSS` |
| `dbo.usp_BillingRequest_Sub01_Insert_V2` | `DataCenterV1`, `SSS` |
| `dbo.usp_BillingRequestGroup_Select` | `ClaimMiscellaneous`, `DataCenterV1`, `SSS` |
| `dbo.usp_BillingRequestGroupById_Select` | `ClaimMiscellaneous` |
| `dbo.usp_BillingRequestItem_Select` | `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_BillingRequestResultDetailLog_Select` | `DataCenterV1` |
| `dbo.usp_BillingRequestValidate_Select` | `ClaimMiscellaneous`, `ClaimOnlineV2`, `SSS`, `SSSPA` |
| `dbo.usp_CheckCompanyBankAccount_Select` | `SSS`, `SSSPA` |
| `dbo.usp_ClaimHeaderDetail_Select` | `SSS` |
| `dbo.usp_ClaimHeaderGroupImport_Insert` | `ClaimMiscellaneous`, `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_ClaimHeaderGroupImport_Select` | `ClaimMiscellaneous`, `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_ClaimHeaderGroupImportIsValidated_Select` | `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `dbo.usp_ClaimHeaderGroupType_Select` | `ClaimMiscellaneous` |
| `dbo.usp_ClaimHeaderGroupValidateAmountPay_Select` | `ClaimMiscellaneous`, `ClaimOnlineV2`, `SSS`, `SSSPA` |
| `dbo.usp_ClaimPayBack_Select` | `DataCenterV1` |
| `dbo.usp_ClaimPayBackByTransfer_Select` | `DataCenterV1` |
| `dbo.usp_ClaimPayBackDetailByHeader_Select` | `DataCenterV1`, `SSS` |
| `dbo.usp_ClaimPayBackDetailXClaim_Select` | `ClaimMiscellaneous`, `uatclaimmisc` |
| `dbo.usp_ClaimPayBackForGroupTransfer_Select` | `DataCenterV1` |
| `dbo.usp_ClaimPayBackReportCompensate_Select` | `DataCenterV1`, `SSS` |
| `dbo.usp_ClaimPayBackReportNonClaimCompensate_Select` | `ClaimMiscellaneous`, `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_ClaimPayBackReportNonClaimCompensateDetail_Select` | `ClaimMiscellaneous`, `ClaimOnlineV2`, `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_ClaimPayBackSearchXClaimMisc_Select` | `ClaimMiscellaneous`, `uatclaimmisc` |
| `dbo.usp_ClaimPayBackSubGroup_Insert` | `SSS` |
| `dbo.usp_ClaimPayBackSubGroup_Insert_Backup_20260525` | `SSS` |
| `dbo.usp_ClaimPayBackSubGroup_Select` | `DataCenterV1`, `SSS` |
| `dbo.usp_ClaimPayBackSubGroupRePayTransfer_Select` | `DataCenterV1`, `SSS` |
| `dbo.usp_ClaimPayBackSubGroupTransactionDetails_Select` | `DataCenterV1`, `SSS` |
| `dbo.usp_ClaimPayBackTransferAccountConfigData_Select` | `DataCenterV1` |
| `dbo.usp_ClaimPayBackTransferNonClaimCompensateReport_Select` | `ClaimMiscellaneous`, `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_ClaimPayBackTrasferReport_Select` | `DataCenterV1`, `SSS` |
| `dbo.usp_ClaimPaymentType_Select` | `ClaimMiscellaneous` |
| `dbo.usp_CountDocumentClaimByClaimHeaderGroupCode_Select` | `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `dbo.usp_DashboardClaimRejectCountAndAmountTotalChart_Select` | `DataCenterV1` |
| `dbo.usp_GetClaimHeaderGroupImportDetailById_Select` | `ClaimMiscellaneous`, `SSS`, `SSSPA`, `uat`, `uatclaimmisc` |
| `dbo.usp_GetDocumentIdDocStorage_Select` | `ClaimMiscellaneous`, `ClaimOnlineV2`, `SSS`, `SSSPA` |
| `dbo.usp_GetDocumentIdDocStorageByClaimCode_Select` | `ClaimOnlineV2` |
| `dbo.usp_GetS3ByBillingRequestGroupId_Select` | `ISC_SmileDoc`, `SSS` |
| `dbo.usp_HospitalAccountDetails_Select` | `DataCenterV1`, `SSS` |
| `dbo.usp_MedicalBillAttachment_Insert` | `ISC_DataCenter`, `ISC_SmileDoc` |
| `dbo.usp_MedicalBillDocument_Insert` | `ISC_DataCenter`, `ISC_SmileDoc` |
| `dbo.usp_MedicalBillDocumentData_Insert` | `ISC_DataCenter`, `ISC_SmileDoc` |
| `dbo.usp_MedicalBillsReport_Select` | `DataCenterV1`, `SSS` |
| `dbo.usp_MedicalBillsReportByClaimPayBackSubGroupId_Select` | `SSS`, `SSSPA` |
| `dbo.usp_OrganizeInfo_Select` | `DataCenterV1`, `SSS` |
| `dbo.usp_Out2ApproveMonitorReport_Select` | `SSS` |
| `dbo.usp_PersonalInfo_Select` | `DataCenterV1` |
| `dbo.usp_ProductType_Select` | `DataCenterV1` |
| `dbo.usp_Province_Select` | `SSS` |
| `dbo.usp_Report_AmountPaymentReport_Select` | `SSS`, `SSSPA` |
| `dbo.usp_Report_BillingRejectClaim_select` | `SSS`, `SSSPA` |
| `dbo.usp_Report_BillingRequest_Select` | `SSS` |
| `dbo.usp_Report_ClaimPayBackDetailCancelled_Select` | `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_Report_ClaimPayBackFinancialSMITransaction_Select` | `ClaimOnlineV2`, `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_Report_ClaimPayBackFinancialTransactionDetailSMI_Select` | `SSS`, `SSSPA` |
| `dbo.usp_Report_ClaimPayBackTransfer_Select_BackUp` | `ClaimOnlineV2`, `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_Report_ClaimPayBackTransferAll_Select` | `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_Report_ClaimPayBackTransferHospital_Select` | `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_Report_EstimatePaymentReport_Select` | `SSS` |
| `dbo.usp_Report_OutStandingBalanceDetail_Select` | `SSS`, `SSSPA` |
| `dbo.usp_Report_PAClaimBeforePolicyApproval_Select` | `ClaimOnlineV2`, `DataCenterV1`, `SSSPA` |
| `dbo.usp_Report_PaymentDifferenceResult_Select` | `SSS`, `SSSPA` |
| `dbo.usp_ReportBillingRequestResultConfirm_Select` | `SSS`, `SSSPA` |
| `dbo.usp_S3UploaderConfig_Select` | `S3Uploader` |
| `dbo.usp_SearchClaimMiscHomeExport_Select` | `ClaimMiscellaneous` |
| `dbo.usp_SearchClaimMiscPersonExport_Select` | `ClaimMiscellaneous` |
| `dbo.usp_TmpClaimHeaderGroupImport_Validate` | `DataCenterV1`, `SSS`, `SSSPA` |
| `dbo.usp_TmpClaimHeaderGroupImport_Validate_V2` | `ClaimMiscellaneous`, `ClaimOnlineV2`, `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `dbo.usp_TmpClaimHeaderGroupImport_Validate_V2_Backup_Motor_20260311` | `ClaimMiscellaneous`, `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `dbo.usp_TmpClaimHeaderGroupImport_Validate_V2_Backup_Validate_Policy` | `ClaimMiscellaneous`, `DataCenterV1`, `ISC_SmileDoc`, `SSS`, `SSSPA` |
| `dbo.usp_TmpClaimHeaderGroupImportDetail_Select` | `ISC_SmileDoc` |
