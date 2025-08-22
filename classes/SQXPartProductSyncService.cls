public with sharing class SQXPartProductSyncService {
	public static void syncPartsToProducts(Boolean skipPermissionCheck) {
        if (!skipPermissionCheck && !FeatureManagement.checkPermission('CQ_Product_Admin')) {
            throw new MissingPermissionException('Missing permission: CQ_Product_Admin');
        }

        List<SQX_Part__c> parts = [
            SELECT Id, Name, Part_Number__c, Product__c
            FROM SQX_Part__c
            WHERE Active__c = true AND Product__c = null
        ];

        if (parts.isEmpty()) return;

        Set<String> partNumbers = new Set<String>();
        Map<String, SQX_Part__c> numberToPart = new Map<String, SQX_Part__c>();

        for (SQX_Part__c part : parts) {
            if (String.isNotBlank(part.Part_Number__c)) {
                partNumbers.add(part.Part_Number__c);
                numberToPart.put(part.Part_Number__c, part);
            }
        }

        Map<String, Product2> existingProducts = new Map<String, Product2>();
        for (Product2 prod : [
            SELECT Id, ProductCode FROM Product2 WHERE ProductCode IN :partNumbers
        ]) {
            existingProducts.put(prod.ProductCode, prod);
        }

        List<Product2> productsToInsert = new List<Product2>();
        List<SQX_Part__c> partsToUpdate = new List<SQX_Part__c>();

        for (SQX_Part__c part : parts) {
            Product2 match = existingProducts.get(part.Part_Number__c);
            if (match == null) {
                Product2 newProd = new Product2(
                    Name = part.Name,
                    ProductCode = part.Part_Number__c,
                    IsActive = true
                );
                productsToInsert.add(newProd);
            } else {
                part.Product__c = match.Id;
                partsToUpdate.add(part);
            }
        }

        if (!productsToInsert.isEmpty()) {
            insert productsToInsert;
            for (Product2 inserted : productsToInsert) {
                SQX_Part__c part = numberToPart.get(inserted.ProductCode);
                if (part != null) {
                    part.Product__c = inserted.Id;
                    partsToUpdate.add(part);
                }
            }
        }

        if (!partsToUpdate.isEmpty()) {
            update partsToUpdate;
        }
    }

    // Default method (used in prod)
    public static void syncPartsToProducts() {
        syncPartsToProducts(false);
    }
public class MissingPermissionException extends Exception {}

}