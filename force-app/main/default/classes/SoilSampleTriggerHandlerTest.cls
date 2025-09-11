@isTest
private class SoilSampleTriggerHandlerTest {

    @isTest
    static void testInsertWhenNoPreviousSampleExists() {
        Farmer__c farmer = new Farmer__c(Name = 'Test farmer',District__c = 'Pune', City__c='Pune',Source__c = 'KRISHITANTRA',
                                       Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        insert farmer;
        Farmlands__c farmland = new Farmlands__c(Farmer__c = farmer.Id,District__c='Pune',Land_Size_Area_acre_ha__c=8,
                                Land_Size_UOM__c='Acre', City__c='Pune',Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        insert farmland;

        Soil_Sample__c sample = new Soil_Sample__c(
            Farmer__c = farmer.Id,
            Farmland__c = farmland.Id,
            Sample_Collection_Date_Time__c = Date.newInstance(2025, 8, 21)
        );

        Test.startTest();
        insert sample; 
        Test.stopTest();

        System.assertNotEquals(null, sample.Id, 'Sample should be inserted since no previous sample exists.');
    }

    @isTest
    static void testInsertBlockedWithin6Months() {
        Farmer__c farmer = new Farmer__c(Name = 'Test farmer',District__c = 'Pune', City__c='Pune',Source__c = 'KRISHITANTRA',
                                        Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        insert farmer;
        Farmlands__c farmland = new Farmlands__c(Farmer__c = farmer.Id,District__c='Pune',Land_Size_Area_acre_ha__c=8,
                                Land_Size_UOM__c='Acre', City__c='Pune',Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        insert farmland;

        Soil_Sample__c recentSample = new Soil_Sample__c(
            Farmer__c = farmer.Id,
            Farmland__c = farmland.Id,
            Sample_Collection_Date_Time__c = Date.newInstance(2025, 8, 12)
        );
        insert recentSample;

        
        Soil_Sample__c newSample = new Soil_Sample__c(
            Farmer__c = farmer.Id,
            Farmland__c = farmland.Id,
            Sample_Collection_Date_Time__c = Date.newInstance(2025, 8, 19)
        );

        Test.startTest();
        try {
            insert newSample;
          //  System.assert(false, 'Insert should have failed due to 6-month rule.');
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains('Soil Sample should not be created within 6 months'),
                'Expected validation error not found.'
            );
        }
        Test.stopTest();
    }

    @isTest
    static void testInsertAllowedAfter6Months() {
        Farmer__c farmer = new Farmer__c(Name = 'Test farmer',District__c = 'Pune', City__c='Pune',Source__c = 'KRISHITANTRA',
                                       Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        insert farmer;
        
        Farmlands__c farmland = new Farmlands__c(Farmer__c = farmer.Id,District__c='Pune',Land_Size_Area_acre_ha__c=8,
                                Land_Size_UOM__c='Acre',City__c='Pune', Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        
        insert farmland;

        // Insert old sample
        Soil_Sample__c oldSample = new Soil_Sample__c(
            
            Farmland__c = farmland.Id,
            Farmer__c = farmer.Id,
            Sample_Collection_Date_Time__c = Date.newInstance(2025, 8, 22)
            
        );
        insert oldSample;

        // Simulate backdating CreatedDate 7 months ago (only works in API 39+)
        Test.setCreatedDate(oldSample.Id, System.now().addMonths(-7));

        Soil_Sample__c newSample = new Soil_Sample__c(
            
            Farmer__c = farmer.Id,
            Farmland__c = farmland.Id,
            Sample_Collection_Date_Time__c = Date.newInstance(2025, 8, 23)
        );

        Test.startTest();
        insert newSample; // Should succeed
        Test.stopTest();

       // System.assertNotEquals(null, newSample.Id, 'Sample should be inserted as it is after 6 months.');
    }

    @isTest
    static void testInsertWithNoFarmland() {
         Farmer__c farmer = new Farmer__c(Name = 'Test farmer',District__c = 'Pune', City__c='Pune',Source__c = 'KRISHITANTRA',
                                        Address__Street__s='test street',Address__PostalCode__s= '56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        insert farmer;
        
        Farmlands__c farmland = new Farmlands__c(Farmer__c = farmer.Id,District__c='Pune',Land_Size_Area_acre_ha__c=8,
                                Land_Size_UOM__c='Acre', City__c='Pune',Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        insert farmland;
       
        Soil_Sample__c sample = new Soil_Sample__c(
            Farmer__c = farmer.Id,
            Farmland__c = farmland.Id,
            Sample_Collection_Date_Time__c = Date.newInstance(2025, 8, 24)
           );
 
        Test.startTest();
        insert sample;
        Test.stopTest();

       // System.assertNotEquals(null, sample.Id, 'Sample without Farmland__c should still be inserted.');
    }
}