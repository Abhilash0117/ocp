@isTest
public class OtherFertilizersControllerTest {
	@testSetUp
    static void setupData(){
        List<Fertilizer__c> ferts = new List<Fertilizer__c>{
            new Fertilizer__c(Name = 'Other(Primary)'),
            new Fertilizer__c(Name = 'Other(Secondary)'),
            new Fertilizer__c(Name = 'Other(Biofertilizer)')
          };
		insert ferts;	        
    }
    
    @isTest
    static void testGetOtherFertilizerTags() {
        Test.startTest();
        Map<String, Id> result = OtherFertilizersController.getOtherFertilizerTags();
        Test.stopTest();
        
        System.assertEquals(3, result.size(), 'Should return 3 fertilizer mappings');
        System.assertNotEquals(null, result.get('Primary Fertilizer'));
        System.assertNotEquals(null, result.get('Secondary/Micronutrients'));
        System.assertNotEquals(null, result.get('Biofertilizer'));
    }
    
    @isTest
    static void testSaveFertilizerUsages_Positive() {
        // Fetch a fertilizer ID
        Id fertId = [SELECT Id FROM Fertilizer__c WHERE Name = 'Other(Primary)' LIMIT 1].Id;
        
        // Build wrapper data
        OtherFertilizersController.FertilizerUsageWrapper wrapper = 
            new OtherFertilizersController.FertilizerUsageWrapper();
                wrapper.fertilizerId = String.valueOf(fertId);
                wrapper.fertilizerName = 'Test Fertilizer Name';
                wrapper.consumptionQty = '10';
                wrapper.consumptionUOM = 'Kg';
                wrapper.mrpQty = '5';
                wrapper.mrpUOM = 'Ltr';
        
        Test.startTest();
        OtherFertilizersController.saveFertilizerUsages(new List<OtherFertilizersController.FertilizerUsageWrapper>{ wrapper });
        Test.stopTest();
        
        // Verify record inserted
        List<Fertilizer_Usage__c> usages = [SELECT Id, Fertilizer__c, Biofertilizer_use_Name_and_quantity__c 
                                            FROM Fertilizer_Usage__c];
        System.assertEquals(1, usages.size(), 'One usage record should be inserted');
        System.assertEquals(wrapper.fertilizerName, usages[0].Biofertilizer_use_Name_and_quantity__c);
    }
    
    @isTest
    static void testSaveFertilizerUsages_Exception() {
        OtherFertilizersController.FertilizerUsageWrapper wrapper = 
            new OtherFertilizersController.FertilizerUsageWrapper();
        wrapper.fertilizerName = 'No ID Fertilizer'; // no fertilizerId provided
        
        Boolean exceptionThrown = false;
        try {
            Test.startTest();
            OtherFertilizersController.saveFertilizerUsages(new List<OtherFertilizersController.FertilizerUsageWrapper>{ wrapper });
            Test.stopTest();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            //System.assert(e.getMessage().contains('Fertilizer ID is required'));
        }
        System.assertEquals(true, exceptionThrown, 'Exception should have been thrown for missing fertilizerId');
    }
}