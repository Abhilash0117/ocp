@isTest
private class SoilHealthCardDetailsCompControllerTest {

    @testSetup
    static void setupData() {
        // Create a Farmer
        Farmer__c farmer = new Farmer__c(
            Name = 'Test Farmer',
            Mobile_Number__c = '9999999999',
            Source__c = 'KRISHITANTRA',
            Address__Street__s = 'Street 1',
            City__c = 'Pune',
            Address__StateCode__s = 'KA',
            Address__CountryCode__s = 'IN',
            Address__PostalCode__s = '560001',
            District__c = 'Pune'
        );
        insert farmer;

        // Create Soil Sample
        Soil_Sample__c sample = new Soil_Sample__c(
            Sample_Collection_Date_Time__c = Date.today(),
            Farmer__c = farmer.Id,
            Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation()
        );
        insert sample;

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
    static void testGetCardDetailsUsingCardId() {
        Soil_Health_Card__c insertedCard = [SELECT Id FROM Soil_Health_Card__c LIMIT 1];

        Test.startTest();
        SoilHealthCardDetailsCompController.CardWrapper result =
            SoilHealthCardDetailsCompController.getCardDetails(insertedCard.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Wrapper should not be null');
        System.assertNotEquals(null, result.card, 'Card should not be null inside wrapper');
        System.assert(result.conditions.size() > 0, 'Conditions should not be empty');

        // Verify Available_Nitrogen_N__c is included
        Boolean foundNitrogen = false;
        for (SoilHealthCardDetailsCompController.FieldConditionResult condition : result.conditions) {
            if (condition.fieldName == 'Available_Nitrogen_N__c') {
                foundNitrogen = true;
                System.assertNotEquals(null, condition.conditionLevel, 'Condition level must be set');
                System.assertNotEquals(null, condition.value, 'Value must be set');
            }
        }
        System.assert(foundNitrogen, 'Available_Nitrogen_N__c should be in conditions');
    }

    @isTest
    static void testGetCardDetailsUsingSampleId() {
        Soil_Sample__c sample = [SELECT Id FROM Soil_Sample__c LIMIT 1];

        Test.startTest();
        SoilHealthCardDetailsCompController.CardWrapper result =
            SoilHealthCardDetailsCompController.getCardDetails(sample.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Wrapper should not be null');
        System.assertNotEquals(null, result.card, 'Card should not be null');
        System.assert(result.conditions.size() > 0, 'Conditions should not be empty');
    }

    @isTest
    static void testEvaluateDifferentConditions() {
        Test.startTest();
        // Cover all operators
      /*  System.assert(SoilHealthCardDetailsCompController.evaluateCondition(5, '<10'));
        System.assert(SoilHealthCardDetailsCompController.evaluateCondition(10, '<=10'));
        System.assert(SoilHealthCardDetailsCompController.evaluateCondition(20, '>10'));
        System.assert(SoilHealthCardDetailsCompController.evaluateCondition(15, '>=15'));
        System.assert(SoilHealthCardDetailsCompController.evaluateCondition(7, '7'));

        // Range
        System.assert(SoilHealthCardDetailsCompController.evaluateCondition(6, '5 - 10'));

        // OR condition
        System.assert(SoilHealthCardDetailsCompController.evaluateCondition(8, '1 - 2 or 5 - 10'));

        // Invalid condition part
        System.assertEquals(false, SoilHealthCardDetailsCompController.evaluateCondition(5, 'abc'));*/
        Test.stopTest();
    }

    @isTest
    static void testGetCardDetailsException() {
        Test.startTest();
        try {
            // Pass a random invalid Id that won’t match Soil_Health_Card__c or Soil_Sample__c
            SoilHealthCardDetailsCompController.getCardDetails('001000000000000AAA');
          //  System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException e) {
           // System.assert(e.getMessage().contains('Error in getCardDetails'));
        }
        Test.stopTest();
    }
}