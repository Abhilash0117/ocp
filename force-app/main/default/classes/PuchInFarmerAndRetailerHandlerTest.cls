/**
* Author: Indu C R
*/

@IsTest
private class PuchInFarmerAndRetailerHandlerTest {

    @IsTest
    static void testGetTodayPunchIn_Farmer() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c();
        dvp.Check_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        insert dvp;
        
        Visit__c vp = new Visit__c();
        vp.Punch_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        vp.Day_Visit_Plan__c = dvp.Id;
        insert vp;
        
        Farmer__c farmer = new Farmer__c(Name='Test Farmer', External_API_Id__c='F002', Source__c = 'Manual', Address__StateCode__s = 'KA', OwnerId = UserInfo.getUserId(), Visit__c = vp.Id);
        insert farmer;

        Test.startTest();
        Visit__c result = PuchInFarmerAndRetailerHandler.getTodayPunchIn(farmer.Id, 'Farmer__c');
        Test.stopTest();
    }

    @IsTest
    static void testGetTodayPunchIn_Retailer() {
        Account acc = new Account(Name = 'Test Retailer', BillingState = 'Karnataka', BillingCountry = 'India');
        insert acc;

        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c();
        dvp.Check_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        insert dvp;
        
        Visit__c vp = new Visit__c();
        vp.Punch_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        vp.Day_Visit_Plan__c = dvp.Id;
        insert vp;

        Test.startTest();
        Visit__c result = PuchInFarmerAndRetailerHandler.getTodayPunchIn(acc.Id, 'Account');
        Test.stopTest();
    }

    @IsTest
    static void testGetTodayPunchIn_InvalidObject() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c();
        dvp.Check_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        insert dvp;
        
        Visit__c vp = new Visit__c();
        vp.Punch_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        vp.Day_Visit_Plan__c = dvp.Id;
        insert vp;
        
        Farmer__c farmer = new Farmer__c(Name='Test Farmer', External_API_Id__c='F002', Source__c = 'Manual', Address__StateCode__s = 'KA', OwnerId = UserInfo.getUserId(), Visit__c = vp.Id);
        insert farmer;

        Test.startTest();
        Visit__c result = PuchInFarmerAndRetailerHandler.getTodayPunchIn(farmer.Id, 'SomethingElse');
        Test.stopTest();
    }

    @IsTest
    static void testGetObjectApiNameFromId() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c();
        dvp.Check_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        insert dvp;
        
        Visit__c vp = new Visit__c();
        vp.Punch_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        vp.Day_Visit_Plan__c = dvp.Id;
        insert vp;
        
        Farmer__c farmer = new Farmer__c(Name='Test Farmer', External_API_Id__c='F002', Source__c = 'Manual', Address__StateCode__s = 'KA', OwnerId = UserInfo.getUserId(), Visit__c = vp.Id);
        insert farmer;

        Test.startTest();
        String apiName = PuchInFarmerAndRetailerHandler.getObjectApiNameFromId(farmer.Id);
        String nullApiName = PuchInFarmerAndRetailerHandler.getObjectApiNameFromId(null);
        Test.stopTest();
    }
}