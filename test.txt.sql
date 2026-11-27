--Passstorecode in @Passtorecodehere
BEGIN TRY
   BEGIN TRANSACTION

		DECLARE @MaxBatchID BIGINT
		DECLARE @StoreCode INT
		SET @MaxBatchID = (SELECT LastBatchID FROM BatchSeries (UPDLOCK) WHERE ID=1)
		SET @StoreCode = @Passtorecodehere

		INSERT Batches(ProductCode,BatchCode,BatchID,PurchasePrice,PurchaseUnit,SaleUnit,MRP,PurchaseTaxCode,SalePrice,
					   SalesTaxCode,LocationID,StoreCode,RegionCode,Stock,IsActive,LastReceiveDate,
					   CreatedDate,PurchasePrice2,ItemCost2,ItemCost,SupplierCode,CreatedBy)
		SELECT
				P.ProductCode,
				@MaxBatchID+ROW_NUMBER() OVER(ORDER BY P.ProductCode) AS BatchCode,
				@MaxBatchID+ROW_NUMBER() OVER(ORDER BY P.ProductCode) AS BatchID,
				P.PurchasePrice
				,P.PurchaseUnit
				,P.SalesUnit
				,P.MRP
				,1
				,P.SalesPrice
				,1
				,1 AS LocationID
				,S.StoreCode
				,S.RegionCode
				,0 AS Stock
				
				,1 AS IsActive
				,GETDATE() AS LastReceiveDate
				,GETDATE() AS CreatedDate
				,P.PurchasePrice AS PurchasePrice2
				,P.PurchasePrice AS ItemCost2
				,P.PurchasePrice AS ItemCost
				,P.SupplierCode AS SupplierCode
				,'BatchCreationQuery' As CreatedBy
		FROM Products P
		INNER JOIN Store S ON S.StoreCode = @StoreCode
		LEFT JOIN Batches B ON B.ProductCode = P.ProductCode AND B.StoreCode=@StoreCode
		WHERE B.ProductCode IS NULL and ( P.Classification=1  or P.InventoryNotToBeMaintained=1 or IsGiftVoucherProduct=1 or P.DoNotCheckStock=1 )

		DECLARE @RowCount BIGINT
		SET @RowCount= @@ROWCOUNT

		UPDATE BatchSeries SET LastBatchID=LastBatchID+@RowCount  WHERE ID=1
	COMMIT TRANSACTION
END TRY
BEGIN CATCH
	ROLLBACK TRANSACTION
	SELECT ERROR_MESSAGE()
	RETURN
END CATCH