@isTest
public class trialUsageNewButtonOverrideCtrlTest {
 /*@testSetup
    static void setupData() {
        Trial__c trial = new Trial__c(
        Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation(),
        Start_Date__c = Date.newInstance(2020,3,20),
        Crop__c = 'Soybean',
        Land_Size__c = 9,
        Land_Size_UOM__c = 'Kg/acre'
        );
        insert trial;

        Trial_Usage__c trialUsage = new Trial_Usage__c(
            
            Trial__c = trial.Id,
            Plot_1_Product_Used__c = 'DAP;TSP',
            Plot_2_Product_Used__c = 'DAP;TSP',
            Parameters__c = 'Ca/K Ratio;Mg/K Ratio',
            Moment_Of_Application__c = 'Flowering'
        );
        insert trialUsage;
    }

    @isTest
    static void testSaveTrialUsage() {
        
        Trial__c trial1 = new Trial__c(
        Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation(),
        Start_Date__c = Date.newInstance(2020,3,20),
        Crop__c = 'Soybean',
        Land_Size__c = 9,
        Land_Size_UOM__c = 'Kg/acre'
        );
        insert trial1;
        
        // Get SObject field map
        Map<String, Schema.SObjectField> fieldsMap = Schema.SObjectType.Trial_Usage__c.fields.getMap();

        // Construct field map with a few fields
        Map<String, Object> testFieldMap = new Map<String, Object>{
            'Name' => 'New Trial Usage',
            'Parameters__c' => 'Soil Health Indicators',
            'Moment_Of_Application__c' => 'Germination',
            'Trial__c' => trial1.Id   
        };

        Test.startTest();
        String resultId = trialUsageNewButtonOverride_Controller.saveTrialUsage(testFieldMap);
        Test.stopTest();

        System.assertNotEquals(null, resultId, 'Trial Usage ID should not be null');

        Trial_Usage__c inserted = [SELECT Id, Name, Parameters__c FROM Trial_Usage__c WHERE Id = :resultId];
        System.assertEquals('Soil Health Indicators', inserted.Parameters__c);
    }

    @isTest
    static void testSaveTrialUsage_EmptyMap() {
        Test.startTest();
        try {
            trialUsageNewButtonOverride_Controller.saveTrialUsage(new Map<String, Object>());
            System.assert(false, 'Expected AuraHandledException was not thrown');
        } catch (AuraHandledException ex) {
            //System.assertEquals('No field data received.', ex.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testGetExistingTrialUsageRecord() {
        Trial_Usage__c existing = [SELECT Id FROM Trial_Usage__c LIMIT 1];

        Test.startTest();
        Trial_Usage__c result = trialUsageNewButtonOverride_Controller.getExistingTrialUsageRecord(existing.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Returned Trial_Usage__c should not be null');
        System.assertEquals(existing.Id, result.Id, 'Returned record should match the test record');
    }
*/
}