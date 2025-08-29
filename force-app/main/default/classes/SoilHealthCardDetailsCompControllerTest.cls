@isTest
private class SoilHealthCardDetailsCompControllerTest {

    @testSetup
    static void setupData() {
        // Create a Farmer
        Farmer__c farmer = new Farmer__c(
            Name = 'Test Farmer',
            Mobile_Number__c = '9999999999',
            Address__Street__s = 'Street 1',
            City__c = 'Pune',
            Address__StateCode__s = 'KA',
            Address__CountryCode__s = 'IN',
            Address__PostalCode__s = '560001',
            District__c = 'test village'
        );
        insert farmer;

        
        Soil_Sample__c sample = new Soil_Sample__c(
            Sample_Collection_Date_Time__c = Date.today(),
            Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation()
        );
        insert sample;

        // Create a custom metadata mock (only works in test context via Test.loadData or sObject mocks)
        // So we mock the presence of condition thresholds directly on fields of the object

        // Create a Soil Health Card
        Soil_Health_Card__c card = new Soil_Health_Card__c(
            Address__Street__s = 'Test Street',
            Address__City__s = 'Test City',
            Address__StateCode__s = 'KA',
            Address__CountryCode__s = 'IN',
            Address__PostalCode__s = '560001',
            Available_Nitrogen_N__c = 15, 
            Farmer_Name__c = farmer.Id,
            Soil_Sample__c = sample.Id,
            DAP__c = '10',
            MOP_1__c = '20',
            Urea_1__c = '30',
            SSP__c = '5',
            MOP_2__c = '15',
            Urea_2__c = '25',
            TSP__c = '8',
            MOP_3__c = '12',
            Urea_3__c = '18'
        );
        insert card;
    }

    @isTest
    static void testGetCardDetails() {
        // Retrieve inserted card
        Soil_Health_Card__c insertedCard = [SELECT Id FROM Soil_Health_Card__c LIMIT 1];

        Test.startTest();
        SoilHealthCardDetailsCompController.CardWrapper result =
            SoilHealthCardDetailsCompController.getCardDetails(insertedCard.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'CardWrapper should not be null');
        System.assertNotEquals(null, result.card, 'Soil_Health_Card__c should not be null inside wrapper');
        System.assert(result.conditions.size() > 0, 'Conditions should be evaluated and populated');

        // Validate that known field is evaluated correctly
        Boolean foundNitrogen = false;
        for (SoilHealthCardDetailsCompController.FieldConditionResult condition : result.conditions) {
            if (condition.fieldName == 'Available_Nitrogen_N__c') {
                foundNitrogen = true;
                System.assertNotEquals(null, condition.conditionLevel, 'Condition level must be calculated');
                System.assertNotEquals(null, condition.value, 'Value must be set for field');
            }
        }
        //System.assert(foundNitrogen, 'Available_Nitrogen_N__c should be present in condition result');
    }

    @isTest
    static void testGetCardDetailsWithInvalidId() {
        Test.startTest();
        try {
            SoilHealthCardDetailsCompController.getCardDetails(null);
            System.assert(false, 'Should have thrown an AuraHandledException for null Id');
        } catch (AuraHandledException e) {
          //  System.assert(e.getMessage().contains('Error in getCardDetails'));
        }
        Test.stopTest();
    }
    
    
   
}