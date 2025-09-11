/**
* Author: Indu C R
*/

@IsTest
private class DistrictLookupServiceTest {

    private class SuccessMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody(
                '[{"Message":"OK","Status":"Success","PostOffice":[' +
                '{"Name":"TestDistrict","District":"TestDistrict","State":"TestState","Pincode":"123456"}]}]'
            );
            return res;
        }
    }

    private class ErrorMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Error');
            return res;
        }
    }

    @IsTest
    static void testGetDetailsByDistrict_success() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        Test.startTest();
        List<DistrictLookupService.DistrictResult> results =
            DistrictLookupService.getDetailsByDistrict('TestDistrict');
        Test.stopTest();
    }

    @IsTest
    static void testGetDetailsByDistrict_failure() {
        Test.setMock(HttpCalloutMock.class, new ErrorMock());

        Test.startTest();
        List<DistrictLookupService.DistrictResult> results =
            DistrictLookupService.getDetailsByDistrict('InvalidDistrict');
        Test.stopTest();
    }

    @IsTest
    static void testUpdateFarmerAddress_success() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c();
        dvp.Check_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0));
        insert dvp;
        
        Visit__c vp = new Visit__c();
        vp.Punch_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0));
        vp.Day_Visit_Plan__c = dvp.Id;
        insert vp;
        
        Farmer__c farmer = new Farmer__c(Name='Test Farmer', External_API_Id__c='F002', Source__c = 'Manual', Address__StateCode__s = 'KA', OwnerId = UserInfo.getUserId(), Visit__c = vp.Id);
        insert farmer;

        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        DistrictLookupService.Request req = new DistrictLookupService.Request();
        req.farmerId = farmer.Id;
        req.districtName = 'TestDistrict';

        Test.startTest();
        DistrictLookupService.updateFarmerAddress(new List<DistrictLookupService.Request>{ req });
        Test.stopTest();
    }

    @IsTest
    static void testUpdateFarmerAddress_blankDistrict() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c();
        dvp.Check_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        insert dvp;
        
        Visit__c vp = new Visit__c();
        vp.Punch_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        vp.Day_Visit_Plan__c = dvp.Id;
        insert vp;
        
        Farmer__c farmer = new Farmer__c(Name='Test Farmer', External_API_Id__c='F002', Source__c = 'Manual', Address__StateCode__s = 'KA', OwnerId = UserInfo.getUserId(), Visit__c = vp.Id);
        insert farmer;

        DistrictLookupService.Request req = new DistrictLookupService.Request();
        req.farmerId = farmer.Id;
        req.districtName = '';

        Test.startTest();
        DistrictLookupService.updateFarmerAddress(new List<DistrictLookupService.Request>{ req });
        Test.stopTest();
    }
}