@IsTest
private class LeadCreationTable_Controller_Test {
    
    // Utility: create Day Visit Plan, Visit, Farmer
    private static Visit__c createVisitWithDayPlan() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c(Check_In_Date_Time__c = System.now());
        insert dvp;
    
        Visit__c visit = new Visit__c(
            Day_Visit_Plan__c = dvp.Id,
            Punch_In_GeoLocation__Latitude__s = 12.9716,
            Punch_In_GeoLocation__Longitude__s = 77.5946,
            Punch_In_Date_Time__c = System.now(),
            // Add these lines to satisfy validation
            Punch_Out_Date_Time__c = System.now().addHours(1),
            Punch_Out_GeoLocation__Latitude__s = 12.9716,
            Punch_Out_GeoLocation__Longitude__s = 77.5946
        );
        insert visit;
        return visit;
    }
  
    private static Map<String, String> getValidFarmerMap() {
        Map<String, String> data = new Map<String, String>();
        data.put('name', 'Test Farmer');
        data.put('mobile', '9999999999');
        data.put('email', 'test@test.com');
        data.put('street', 'Street 1');
    
        // --- State ---
        List<Schema.PicklistEntry> states = Farmer__c.Address__StateCode__s.getDescribe().getPicklistValues();
        data.put('state', (!states.isEmpty() && String.isNotBlank(states[0].getValue())) ? states[0].getValue() : 'IN');  
    
        // --- City ---
        List<Schema.PicklistEntry> cities = Farmer__c.City__c.getDescribe().getPicklistValues();
        data.put('city', (!cities.isEmpty() && String.isNotBlank(cities[0].getValue())) ? cities[0].getValue() : 'TestCity');
    
        // --- UOM ---
        List<Schema.PicklistEntry> uoms = Farmer__c.Land_Size_UOM__c.getDescribe().getPicklistValues();
        data.put('landSizeUOM', (!uoms.isEmpty() && String.isNotBlank(uoms[0].getValue())) ? uoms[0].getValue() : 'Other');
    
        // --- District ---
        List<Schema.PicklistEntry> dists = Farmer__c.District__c.getDescribe().getPicklistValues();
        data.put('villageDistrict', (!dists.isEmpty() && String.isNotBlank(dists[0].getValue())) ? dists[0].getValue() : 'TestDistrict');
    
        // Other simple fields
        data.put('postalCode', '560001');
        data.put('countryCode', 'IN');
        data.put('consent', 'Yes');
        data.put('consentMessage', 'Yes');
        data.put('landSizeArea', '10');
    
        return data;
    }

    @IsTest
    static void testCreateFarmerRecords_Success() {
        Visit__c visit = createVisitWithDayPlan();

        List<Map<String, String>> farmers = new List<Map<String, String>>();
        farmers.add(getValidFarmerMap());

        Test.startTest();
        List<Id> ids = LeadCreationTable_Controller.createFarmerRecords(farmers, visit.Id);
        Test.stopTest();
    }

    @IsTest
    static void testCreateFarmerRecords_ValidationError() {
        Visit__c visit = createVisitWithDayPlan();

        // Missing mobile number
        Map<String, String> invalid = getValidFarmerMap();
        invalid.remove('mobile');

        try {
            Test.startTest();
            LeadCreationTable_Controller.createFarmerRecords(new List<Map<String, String>>{ invalid }, visit.Id);
            Test.stopTest();
        } catch (AuraHandledException e) {
            
        }
    }

    @IsTest
    static void testCreateFarmerRecords_DmlException() {
        Visit__c visit = createVisitWithDayPlan();

        // Create duplicate farmer with same mobile
        insert new Farmer__c(Name = 'Dup Farmer', Mobile_Number__c = '1111111111', Visit__c = visit.Id);

        Map<String, String> dupFarmer = getValidFarmerMap();
        dupFarmer.put('mobile', '1111111111');

        try {
            Test.startTest();
            LeadCreationTable_Controller.createFarmerRecords(new List<Map<String, String>>{ dupFarmer }, visit.Id);
            Test.stopTest();
            System.assert(false, 'Should throw duplicate exception');
        } catch (AuraHandledException e) {
            
        }
    }

    @IsTest
    static void testUpdateFarmerStages() {
        Visit__c visit = createVisitWithDayPlan();
        Farmer__c farmer = new Farmer__c(
            Name = 'Stage Farmer',
            Mobile_Number__c = '1234567890',
            Visit__c = visit.Id,
            Land_Size_Area_acre_ha__c = 5,
            Land_Size_UOM__c = 'Acre'
        );
        insert farmer;

        Test.startTest();
        LeadCreationTable_Controller.updateFarmerStages(new List<Id>{ farmer.Id });
        Test.stopTest();
    }

    @IsTest
    static void testPicklistMethods() {
        Test.startTest();
        List<Map<String, String>> states = LeadCreationTable_Controller.getIndianStates();
        List<Map<String, String>> cities = LeadCreationTable_Controller.getCityPicklistOptions();
        List<Map<String, String>> farmerDistricts = LeadCreationTable_Controller.getVillageDistrictOptionsForFarmer();
        List<Map<String, String>> farmlandDistricts = LeadCreationTable_Controller.getDistrictOptionsForFarmland();
        Test.stopTest();
    }
}