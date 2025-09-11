/**
* Author: Indu C R
*/

@IsTest
private class soilHealthCardControllerTest {
    
    private static Id setupTestData() {
        Trial__c trial = new Trial__c(
            Land_Size__c = 1,
            Land_Size_UOM__c = 'Kg/acre',
            Start_Date__c = Date.today(),
            Crop__c = 'Wheat'
        );
        insert trial;
    
        Trial_Member__c trialMember = new Trial_Member__c(
            Trial__c = trial.Id
        );
        insert trialMember;
        
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c();
        dvp.Check_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        insert dvp;
        
        Visit__c vp = new Visit__c();
        vp.Punch_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        vp.Day_Visit_Plan__c = dvp.Id;
        insert vp;

        Farmer__c farmer = new Farmer__c(Name='Test Farmer', External_API_Id__c='F002', Source__c = 'Manual', Address__StateCode__s = 'KA', OwnerId = UserInfo.getUserId(), Visit__c = vp.Id);
        insert farmer;
        
        Soil_Sample__c sample = new Soil_Sample__c(
            Farmer__c = farmer.Id,
            Status__c = 'Completed',
            Report_Received_Date__c = Date.today(),     
          //  Report_Upload_Date__c = Date.today() ,
            Sample_Collection_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0))
        );
        insert sample;
    
        Soil_Health_Card__c card = new Soil_Health_Card__c(
            Trial_Member__c = trialMember.Id,
            PH__c = 6.5,
            Electrical_Conductivity__c = 0.8,
            Soil_Sample__c = sample.Id,
            OwnerId = UserInfo.getUserId()
            
        );
        insert card;
    
        return trial.Id;
    }
    
    @IsTest
    static void testGetTrialMembers() {
        Id trialId = setupTestData();

        Test.startTest();
        List<Trial_Member__c> members = soilHealthCardController.getTrialMembers(trialId);
        Test.stopTest();
    }

    @IsTest
    static void testSaveSoilHealthCards() {
        Id trialId = setupTestData();
        Trial_Member__c member = [SELECT Id FROM Trial_Member__c WHERE Trial__c = :trialId LIMIT 1];

        Soil_Health_Card__c newCard = new Soil_Health_Card__c(
            Trial_Member__c = member.Id,
            PH__c = 7.0
        );

        Test.startTest();
        soilHealthCardController.saveSoilHealthCards(new List<Soil_Health_Card__c>{ newCard });
        Test.stopTest();
    }

    @IsTest
    static void testUpdateSoilHealthCards_Success() {
        Id trialId = setupTestData();
        Soil_Health_Card__c card = [SELECT Id, PH__c FROM Soil_Health_Card__c LIMIT 1];
        card.PH__c = 5.8;

        Test.startTest();
        soilHealthCardController.updateSoilHealthCards(new List<Soil_Health_Card__c>{ card });
        Test.stopTest();

        Soil_Health_Card__c updated = [SELECT PH__c FROM Soil_Health_Card__c WHERE Id = :card.Id];
    }
    
    @IsTest
    static void testUpdateSoilHealthCards_Exception() {
        Test.startTest();
        try {
            soilHealthCardController.updateSoilHealthCards(new List<Soil_Health_Card__c>());
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }
}