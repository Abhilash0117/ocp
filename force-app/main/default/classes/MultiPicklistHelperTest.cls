/**
* Author: Indu C R
*/

@IsTest
private class MultiPicklistHelperTest {

    @IsTest
    static void testWithMultiPicklistValues() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c();
        dvp.Check_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        insert dvp;
        
        Visit__c vp = new Visit__c();
        vp.Punch_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        vp.Day_Visit_Plan__c = dvp.Id;
        insert vp;
        
        Farmer__c farmer = new Farmer__c(Name='Test Farmer', External_API_Id__c='F002', Source__c = 'Manual', Address__StateCode__s = 'KA', OwnerId = UserInfo.getUserId(), Visit__c = vp.Id);
        insert farmer;
        
        Farmlands__c farm = new Farmlands__c(
            Crop_Grown_During_Kharif1__c = 'Wheat', Farmer__c = farmer.Id, Land_Size_Area_acre_ha__c = 2, Land_Size_UOM__c = 'Acre', City__c = 'Jaipur'
        );
        insert farm;

        Test.startTest();
        List<MultiPicklistHelper.OutputWrapper> results =
            MultiPicklistHelper.getMultiPicklistValues(new List<Id>{ farm.Id });
        Test.stopTest();
    }

    @IsTest
    static void testWithNullPicklist() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c();
        dvp.Check_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        insert dvp;
        
        Visit__c vp = new Visit__c();
        vp.Punch_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        vp.Day_Visit_Plan__c = dvp.Id;
        insert vp;
        
        Farmer__c farmer = new Farmer__c(Name='Test Farmer', External_API_Id__c='F002', Source__c = 'Manual', Address__StateCode__s = 'KA', OwnerId = UserInfo.getUserId(), Visit__c = vp.Id);
        insert farmer;
        
        Farmlands__c farm = new Farmlands__c(Farmer__c = farmer.Id, Land_Size_Area_acre_ha__c = 2, Land_Size_UOM__c = 'Acre', City__c = 'Jaipur');
        insert farm;

        Test.startTest();
        List<MultiPicklistHelper.OutputWrapper> results =
            MultiPicklistHelper.getMultiPicklistValues(new List<Id>{ farm.Id });
        Test.stopTest();
    }

    @IsTest
    static void testWithEmptyInput() {
        Test.startTest();
        List<MultiPicklistHelper.OutputWrapper> results =
            MultiPicklistHelper.getMultiPicklistValues(new List<Id>());
        Test.stopTest();
    }

    @IsTest
    static void testExceptionPath() {
        Test.startTest();
        // Passing invalid Id (not Farmlands__c)
        List<MultiPicklistHelper.OutputWrapper> results =
            MultiPicklistHelper.getMultiPicklistValues(new List<Id>{ UserInfo.getUserId() });
        Test.stopTest();
    }
}