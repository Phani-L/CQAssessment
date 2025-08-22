@isTest
public class SQXPartProductSyncServiceTest {
	@isTest
    static void testCreatesNewProductAndLinksToPart() {
        // Given: A part with no matching Product
        SQX_Part__c part = new SQX_Part__c(
            Name = 'Screw',
            Part_Number__c = 'SCR-001',
            Active__c = true
        );
        insert part;

        // When: Sync is run (skipping permission check in test)
        Test.startTest();
        SQXPartProductSyncService.syncPartsToProducts(true);
        Test.stopTest();

        // Then: A new Product is created and linked
        SQX_Part__c updatedPart = [
            SELECT Id, Product__c FROM SQX_Part__c WHERE Id = :part.Id
        ];
        System.assertNotEquals(null, updatedPart.Product__c);

        Product2 product = [
            SELECT Id, Name, ProductCode, IsActive FROM Product2 WHERE Id = :updatedPart.Product__c
        ];
        System.assertEquals('Screw', product.Name);
        System.assertEquals('SCR-001', product.ProductCode);
        System.assert(product.IsActive);
    }

    @isTest
    static void testLinksToExistingProduct() {
        // Given: An existing Product
        Product2 existing = new Product2(
            Name = 'Nut',
            ProductCode = 'NUT-007',
            IsActive = true
        );
        insert existing;

        // And a Part with same Part Number
        SQX_Part__c part = new SQX_Part__c(
            Name = 'Nut',
            Part_Number__c = 'NUT-007',
            Active__c = true
        );
        insert part;

        // When: Sync is run
        Test.startTest();
        SQXPartProductSyncService.syncPartsToProducts(true);
        Test.stopTest();

        // Then: Product__c should point to existing Product
        SQX_Part__c updatedPart = [
            SELECT Id, Product__c FROM SQX_Part__c WHERE Id = :part.Id
        ];
        System.assertEquals(existing.Id, updatedPart.Product__c);
    }

    @isTest
    static void testInactivePartIsIgnored() {
        SQX_Part__c part = new SQX_Part__c(
            Name = 'Washer',
            Part_Number__c = 'WSH-001',
            Active__c = false
        );
        insert part;

        Test.startTest();
        SQXPartProductSyncService.syncPartsToProducts(true);
        Test.stopTest();

        part = [SELECT Product__c FROM SQX_Part__c WHERE Id = :part.Id];
        System.assertEquals(null, part.Product__c, 'Inactive parts should be ignored');
    }
}