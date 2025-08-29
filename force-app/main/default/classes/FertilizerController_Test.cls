@isTest
private class FertilizerController_Test {

    @isTest
    static void testFertilizerControllerMethods() {
        // Create sample fertilizer
        Fertilizer__c fert = new Fertilizer__c(Name = 'Urea', Type__c = 'Biofertilizer');
        insert fert;

        // Create sample farmer (Account)
        Farmer__c farmer = new Farmer__c(
            Name = 'Test farmer',District__c = 'test village',City__c='Pune',
                                       Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        insert farmer;

        // Create sample farmland
        Farmlands__c land = new Farmlands__c(
          Farmer__c = farmer.Id,
            District__c='Test district',Land_Size_Area_acre_ha__c=8,
            Land_Size_UOM__c='Kg/ha',City__c='Pune',Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN'
        );
        insert land;

        // Create Fertilizer Usage
        Fertilizer_Usage__c usage = new Fertilizer_Usage__c(
            Fertilizer__c = fert.Id,
            Farmland__c = land.Id,
            Season__c = 'Rabi',
            Crop_Grown__c = 'Wheat',
            Consumption_Quantity__c = '10',
            Consumption_UOM__c = 'kg',
            Feedback__c = 'Good'
        );
        insert usage;

        Test.startTest();

        
        List<FertilizerController.FertilizerUsageWrapper> wrappers =
            FertilizerController.getFertilizersWithUsage(
                land.Id, 'Farmlands__c', 'Rabi', 'Wheat'
            );

        System.assertNotEquals(null, wrappers, 'Wrapper list should not be null');
        System.assertEquals(1, wrappers.size(), 'Should return one wrapper');
        System.assertEquals(fert.Id, wrappers[0].fertilizer.Id, 'Fertilizer ID should match');
        System.assertNotEquals(null, wrappers[0].usage, 'Usage record should be included');

        
        Map<String, String> cropInfo = FertilizerController.getFarmlandCropInfo(land.Id);
       // System.assertEquals('Wheat', cropInfo.get('rabiCrop'));
        //System.assertEquals('Rice', cropInfo.get('kharifCrop'));

        
        List<String> picklistValues = FertilizerController.getFertilizerTypePicklistValues();
       // System.assert(picklistValues.contains('Nitrogen'), 'Picklist should include "Nitrogen"');

        
        usage.Consumption_Quantity__c = '15';
        FertilizerController.saveFertilizerUsages(
            new List<Fertilizer_Usage__c>{ usage },
            land.Id,
            'Farmlands__c',
            'Wheat',
            'Rabi'
        );

        
        Fertilizer_Usage__c newUsage = new Fertilizer_Usage__c(
            Fertilizer__c = fert.Id,
            Consumption_Quantity__c = '20',
            Consumption_UOM__c = 'kg',
            MRP_Quantity__c = '50',
            Current_Stock__c = '30',
            Feedback__c = 'Average'
        );

        FertilizerController.saveFertilizerUsages(
            new List<Fertilizer_Usage__c>{ newUsage },
            farmer.Id,
            'Account',
            'Rice',
            'Kharif'
        );

        Test.stopTest();
    }
}