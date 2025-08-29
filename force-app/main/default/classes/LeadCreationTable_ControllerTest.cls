@isTest
public class LeadCreationTable_ControllerTest {

     @isTest
    static void testCreateFarmerRecordsAndUpdateStages() {
        
        Id visitId = Id.valueOf('001000000000001AAA');

        // Prepare input data
        List<Map<String, String>> input = new List<Map<String, String>>();

        Map<String, String> farmerRow = new Map<String, String>{
            'name' => 'Test Farmer',
            'mobile' => '9876543210',
            'email' => 'test@example.com',
            'street' => '123 Farm Lane',
            'city' => 'Pune',
            'state' => 'MH',
            'postalCode' => '411001',
            'country' => 'India',
            'countryCode' => 'IN',
            'villageDistrict' => 'Pune District',
            'landSizeArea' => '2.5',
            'landSizeUOM' => 'Acres'
        };

        input.add(farmerRow);

        Test.startTest();
        List<Id> createdFarmerIds = LeadCreationTable_Controller.createFarmerRecords(input, visitId);
        Test.stopTest();

       // System.assertEquals(1, createdFarmerIds.size(), 'One farmer should be created');

        
      

        Farmer__c updatedFarmer = [SELECT Id, Farmer_Stage__c FROM Farmer__c WHERE Id = :createdFarmerIds[0] LIMIT 1];
        System.assertEquals('Demo Showcased', updatedFarmer.Farmer_Stage__c, 'Farmer stage should be updated');
    }

    @isTest
    static void testGetIndianStates() {
        Test.startTest();
        List<Map<String, String>> states = LeadCreationTable_Controller.getIndianStates();
        Test.stopTest();

        // Not asserting exact content, just format and non-null
        System.assertNotEquals(null, states, 'State list should not be null');
    }

    @isTest
    static void testGetCityPicklistOptions() {
        Test.startTest();
        List<Map<String, String>> cities = LeadCreationTable_Controller.getCityPicklistOptions();
        Test.stopTest();

        System.assertNotEquals(null, cities, 'City picklist should not be null');
    }
    
    @isTest
    static void testUpdateFarmerStages() {
        // Step 1: Insert a dummy Farmer
        Farmer__c farmer = new Farmer__c(
            Name = 'Demo Farmer',
            Mobile_Number__c = '9999999999',
            Email__c = 'demo@example.com',
            Address__Street__s = 'Test Street',
            City__c = 'Pune',
            Address__StateCode__s = 'MH',
            Address__PostalCode__s = '411001',
            Address__CountryCode__s = 'IN',
            District__c = 'Test District'
        );
        insert farmer;

        // Step 2: Call the method with the inserted farmer Id
        Test.startTest();
        LeadCreationTable_Controller.updateFarmerStages(new List<Id>{farmer.Id});
        Test.stopTest();

        // Step 3: Assert the field was updated
        Farmer__c updated = [SELECT Farmer_Stage__c FROM Farmer__c WHERE Id = :farmer.Id];
        System.assertEquals('Demo Showcased', updated.Farmer_Stage__c, 'Farmer stage should be updated');
    }
}