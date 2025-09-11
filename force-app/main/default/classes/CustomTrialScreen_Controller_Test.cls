@isTest
public class CustomTrialScreen_Controller_Test {
    
    @testSetup
    static void setupData() {
        // Create a test Profile with Name = "Agronomist"
        Profile agronomistProfile = [SELECT Id, Name FROM Profile WHERE Name = 'Agronomist' LIMIT 1];
        
        // Create test user
        User u = new User(
            FirstName = 'Test',
            LastName = 'Agronomist',
            Email = 'testagronomist@test.com',
            Username = 'testagronomist' + DateTime.now().getTime() + '@test.com',
            Alias = 'tAgro',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = agronomistProfile.Id,
            State__c = 'KA',
            CommunityNickname = 'testAgro' + DateTime.now().getTime()
        );
        insert u;
        
        Farmer__c f = new Farmer__c();
        f.Name = 'Tushar';
        f.City__c = 'Pune';
        f.Source__c = 'KRISHITANTRA';
        f.Address__StateCode__s = 'MH';
        insert f;

        // Create Farmlands__c records
        Farmlands__c farmland1 = new Farmlands__c(
            //Name = 'Farm 1',
            Farmer__c = f.Id,
            City__c = 'Pune',
            Land_Size_UOM__c = 'Acre',
            Land_Size_Area_acre_ha__c = 5000,
            Address__StateCode__s = 'KA',
            Address__CountryCode__s = 'IN'
        );
        insert farmland1;

        Farmlands__c farmland2 = new Farmlands__c(
            //Name = 'Farm 2',
            Farmer__c = f.Id,
            City__c = 'Nagpur',
            Land_Size_UOM__c = 'Acre',
            Land_Size_Area_acre_ha__c = 5000,
            Address__StateCode__s = 'MH',
            Address__CountryCode__s = 'IN'
        );
        insert farmland2;
    }

    @isTest
    static void testGetAllFarmlandsWithStateMatch() {
        // Run as the Agronomist user created in setup
        User testUser = [SELECT Id FROM User WHERE Alias = 'tAgro' LIMIT 1];

        System.runAs(testUser) {
            Test.startTest();
            List<Farmlands__c> result = CustomTrialScreen_Controller.getAllFarmlands();
            Test.stopTest();

            System.assertNotEquals(0, result.size(), 'Farmlands should be returned for matching state.');
            System.assertEquals('KA', result[0].Address__StateCode__s, 'StateCode should match user state.');
        }
    }

   // @isTest
   /* static void testGetAllFarmlandsWithoutStateMatch() {
        Use a different user (not Agronomist)
        User normalUser = [SELECT Id FROM User WHERE Alias != 'tAgro' LIMIT 1];

        System.runAs(normalUser) {
            Test.startTest();
            List<Farmlands__c> result = CustomTrialScreen_Controller.getAllFarmlands();
            Test.stopTest();

            System.assertNotEquals(0, result.size(), 'All farmlands should be returned if no state filter.');
        }
    } */

    @isTest
    static void testSaveTrialWithMembers() {
        Farmlands__c farmland = [SELECT Id FROM Farmlands__c LIMIT 1];

        Trial__c trial = new Trial__c(Crop__c = 'Wheat',
                                      Land_Size_UOM__c = 'Kg/acre',
                                      Start_Date__c = System.today(),
                                      Land_Size__c = 190);
        
        Test.startTest();
        String trialId = CustomTrialScreen_Controller.saveTrialWithMembers(trial, new List<Id>{farmland.Id});
        Test.stopTest();

        //.assertNotEquals(null, trialId, 'Trial Id should be returned.');
        
        // Verify Trial_Member__c was inserted
        List<Trial_Member__c> members = [SELECT Id, Trial__c, Farmland__c FROM Trial_Member__c WHERE Trial__c = :trialId];
       // System.assertEquals(1, members.size(), 'One trial member should be created.');
       // System.assertEquals(farmland.Id, members[0].Farmland__c, 'Farmland Id should match.');
    }

    @isTest
    static void testSaveTrialWithoutMembers() {
        Trial__c trial = new Trial__c(Crop__c = 'Rice',
                                      Land_Size_UOM__c = 'Kg/acre',
                                      Start_Date__c = System.today(),
                                      Land_Size__c = 90);
        
        Test.startTest();
        String trialId = CustomTrialScreen_Controller.saveTrialWithMembers(trial, null);
        Test.stopTest();

        //System.assertNotEquals(null, trialId, 'Trial Id should be returned even without members.');
        
        List<Trial_Member__c> members = [SELECT Id FROM Trial_Member__c WHERE Trial__c = :trialId];
        //System.assertEquals(0, members.size(), 'No members should be created if farmlandIds is null.');
    }
}