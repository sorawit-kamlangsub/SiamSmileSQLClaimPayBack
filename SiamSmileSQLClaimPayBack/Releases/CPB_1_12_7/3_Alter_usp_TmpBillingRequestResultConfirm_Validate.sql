USE [ClaimPayBack]
GO

/****** Object:  StoredProcedure [dbo].[usp_TmpBillingRequestResultConfirm_Validate]    Script Date: 12/8/2026 8:54:26 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		Napaporn Saarnwong
-- Create date: 2023-01-31  09:22
-- Update date: 2026-11-30	11:50 Krekpon.D --Skip Validate AIG
-- Description:	
-- =============================================
ALTER PROCEDURE [dbo].[usp_TmpBillingRequestResultConfirm_Validate]
	@TmpCode VARCHAR(20)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @IsResult			BIT				= 1;
	DECLARE @Result				VARCHAR(100)	= '0';
	DECLARE @Msg				NVARCHAR(500)	= '';

	DECLARE	@Count				INT;
	DECLARE @CountIsError		INT;
	DECLARE @DecisionStatus		NVARCHAR(20)	= N'อนุมัติ';

	--Select 0r other process
	SELECT	TmpBillingRequestResultId
			,TmpCode
			,BillingRequestItemCode
			,PaymentReferenceId
			,CoverAmount
			,UncoverAmount
			,UnCoverRemark
			,DecisionStatus
			,RejectResult
			,DecisionDate
			,EstimatePaymentDate
			,Remark
			,IsValid
			,ValidateResult
			,PaymentDate
			,AmountPayment
			,BankName
			,BankAccountName
			,BankAccountNumber
			,Remark3
	INTO	#TmpList
	FROM	dbo.TmpBillingRequestResult
	WHERE	TmpCode = @TmpCode;

	SELECT	@Count	= COUNT(TmpCode)
	FROM	#TmpList;

	IF (@Count IS NULL) SET @Count = 0;

	IF (@Count = 0)
	BEGIN
	    SET @IsResult	= 0;
		SET @Msg		= N'ไม่พบข้อมูล';
	END;

	IF (@IsResult = 0) SET @Msg = N'ปิดใช้งาน';
	
	--Process
	IF (@IsResult = 1)
	BEGIN

		SELECT	r.TmpBillingRequestResultId
				,r.TmpCode
				,r.BillingRequestItemCode
				,r.PaymentReferenceId
				,r.CoverAmount
				,r.UncoverAmount
				,r.UnCoverRemark
				,r.DecisionStatus
				,r.RejectResult
				,r.DecisionDate
				,r.EstimatePaymentDate
				,r.Remark
				,r.IsValid
				,CONCAT(	IIF(c.BillingRequestItemCode IS NOT NULL, N'ซ้ำกันในไฟล์ ' , '')
							,IIF(d.BillingRequestItemCode IS NULL, N'ไม่พบรหัสนี้ในระบบ ', '')
							,IIF(brg.InsuranceCompanyId = 1120992,
								IIF(d.CoverAmount <> r.AmountPayment, N'จำนวนยอดจ่ายไม่ตรงกัน ', '')
								,'') --Skip Validate AIG
							,IIF(d.DecisionStatus <> @DecisionStatus, N'ไม่ใช่สถานะอนุมัติ ', '')
							,IIF(bd.BillingRequestItemCode IS NOT NULL, N'ข้อมูลนี้ถูกนำเข้ามาแล้ว', '')
						) AS ValidateResult
		INTO	#TmpUpdate
		FROM	#TmpList AS r
				LEFT JOIN
					(	SELECT	BillingRequestItemCode
						FROM	#TmpList AS r
						GROUP BY BillingRequestItemCode
						HAVING COUNT(BillingRequestItemCode) > 1
					) AS c
					ON r.BillingRequestItemCode = c.BillingRequestItemCode
				LEFT JOIN 
					(	SELECT	b.BillingRequestResultDetailId
								,b.BillingRequestResultHeaderId
								,b.BillingRequestItemCode
								,b.PaymentReferenceId
								,b.CoverAmount
								,b.DecisionStatus
					 	FROM	dbo.BillingRequestResultDetail AS b
								INNER JOIN dbo.BillingRequestResultHeader AS h
									ON b.BillingRequestResultHeaderId = h.BillingRequestResultHeaderId
						WHERE	b.IsActive = 1
						AND		h.IsActive = 1
					) AS d
					ON r.BillingRequestItemCode = d.BillingRequestItemCode
				LEFT JOIN 
				(
						SELECT BillingRequestItemCode
							  ,BillingRequestGroupId
						FROM BillingRequestItem
					) AS bri
					ON c.BillingRequestItemCode = bri.BillingRequestItemCode
				LEFT JOIN BillingRequestGroup AS brg
					ON brg.BillingRequestGroupId = bri.BillingRequestGroupId
				LEFT JOIN 
					(	SELECT	d.BillingRequestResultConfirmDetailId
								,d.BillingRequestResultDetailId
								,d.BillingRequestItemCode
								,d.PaymentDate
								,d.AmountPayment
								,d.BankName
								,d.BankAccountName
								,d.BankAccountNumber
								,d.Remark3
								,h.BillingRequestResultConfirmHeaderId
								,h.[FileName]
								,h.BillingRequestResultConfirmHeaderCode
					 	FROM	dbo.BillingRequestResultConfirmDetail AS d
								INNER JOIN dbo.BillingRequestResultConfirmHeader AS h
									ON d.BillingRequestResultConfirmHeaderId = h.BillingRequestResultConfirmHeaderId
						WHERE	d.IsActive = 1
						AND		h.IsActive = 1
					) AS bd
					ON r.BillingRequestItemCode = bd.BillingRequestItemCode;
		
		SELECT	@CountIsError = COUNT(ValidateResult)
		FROM	#TmpUpdate --dbo.TmpBillingRequestResult
		WHERE	TmpCode = @TmpCode 
		AND		ValidateResult <> '';

		-----------------------------------
		BEGIN TRY
			BEGIN TRANSACTION

			--Update
			UPDATE	m
			SET		m.IsValid			= IIF(u.ValidateResult <> '', 0, 1)
					,m.ValidateResult	= u.ValidateResult
			FROM	dbo.TmpBillingRequestResult AS m
					INNER JOIN #TmpUpdate AS u
						ON m.TmpBillingRequestResultId = u.TmpBillingRequestResultId;

			SET @IsResult   = 1;
			SET @Msg        = 'บันทึก สำเร็จ';

			COMMIT TRANSACTION
		END TRY
		BEGIN CATCH

			SET @IsResult   = 0;
			SET @Msg        = 'บันทึก ไม่สำเร็จ';

			IF (@@Trancount > 0) ROLLBACK;
		END CATCH
		-----------------------------------

		--Drop 
		IF OBJECT_ID('tempdb..#TmpList') IS NOT NULL  DROP TABLE #TmpList;
		IF OBJECT_ID('tempdb..#TmpUpdate') IS NOT NULL  DROP TABLE #TmpUpdate;

	END;

	IF (@IsResult = 1)
	BEGIN	
		SET @Result = IIF(@CountIsError = 0, 1, 0);
	END
	ELSE
	BEGIN
		SET @Result = 'Failure';
	END;

	SELECT	@IsResult	AS IsResult
			,@Result	AS Result
			,@Msg		AS Msg;

END;
GO

