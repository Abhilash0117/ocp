/**
* Author: Indu C R
*/

@IsTest
private class SoilHealthCardUpdationTest {

    private static String buildValidJson() {
        return '{'
            + '"source": "KRISHITANTRA",'
            + '"farmer": {"id": "F001", "name": "John", "phone": "9999999999", "address": "Street, City, State 123456, India"},'
            + '"plot": {"id": "P001", "plotReferenceCode": "PRC001", "address": "Farm St, Farm City, Karnataka 560001, India", "area": 2, "areaUnit": "Acre", "soilType": "Loamy", "surveyNo": "S123",'
            + '  "location": {"type":"Polygon","coordinates":[[[74.34405896812677],[15.710483955205635]]] }},'
            + '"testCentre": {"id": "TC001", "code": "klonec00157", "name": "Lab", "address": "Lab City"},'
            + '"testDetails": {"id":"T001","externalId":"EXT1","qrCode":"QR1","sampledAt":"2025-01-01T10:00:00Z","completedAt":"2025-01-02T12:00:00Z","crop":"beetroot",'
            + '   "results": {"powerOfHydrogen":{"value":"7.0","unit":"pH"}},'
            + '   "recommendations": {"combination1":[{"name":"Urea","quantity":"20","unit":"kg"}]}}'
            + '}';
    }

    @IsTest
    static void testDoPostHappyPath() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf(buildValidJson());
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }

    @IsTest
    static void testValidationMissingFields() {
        // Missing testDetails.id and farmer.id
        String badJson = '{ "source":"KRISHITANTRA", "farmer":{}, "plot":{}, "testCentre":{}, "testDetails":{} }';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf(badJson);
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }

    @IsTest
    static void testInvalidJsonStructure() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf('{"unexpected":"field"}');
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }

    @IsTest
    static void testInvalidTypes() {
        // plot.area not number, coordinates wrong
        String badJson = '{'
            + '"source":"KRISHITANTRA",'
            + '"farmer":{"id":"F1","name":"X","phone":"1","address":"A"},'
            + '"plot":{"id":"P1","plotReferenceCode":"PR","address":"Addr","area":"notNumber","soilType":"Clay","surveyNo":"S1","location":{"type":"Polygon","coordinates":"bad"}} ,'
            + '"testCentre":{"id":"TC1","name":"Lab","address":"Addr"},'
            + '"testDetails":{"id":"T1","qrCode":"QR","sampledAt":"2025-01-01T00:00:00Z"}'
            + '}';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf(badJson);
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }

    @IsTest
    static void testAddressParserHelpers() {
        SoilHealthCardUpdation.AddressParser parser = new SoilHealthCardUpdation.AddressParser();
        SoilHealthCardUpdation.AddressParser parsed = parser.parse('12 MG Road, Bengaluru, Karnataka 560001, India');
    }

    @IsTest
    static void testPlotCoordinatesHelper() {
        /*Day_Visit_Plan__c dvp = new Day_Visit_Plan__c();
        dvp.Check_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        
        Visit__c vp = new Visit__c();
        vp.Punch_In_Date_Time__c = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0)); //System.now();
        vp.Day_Visit_Plan__c = dvp.Id;*/

        Farmer__c farmer = new Farmer__c(Name='Test Farmer', External_API_Id__c='F002', Source__c = 'KRISHITANTRA', Address__StateCode__s = 'KA');
        //farmer.Visit__c = vp.Id;
        insert farmer;

        List<List<Double>> coords = new List<List<Double>>{
            new List<Double>{77.1, 12.9},
            new List<Double>{77.2, 12.91},
            new List<Double>{77.3, 12.92}
        };

        Test.startTest();
        SoilHealthCardUpdation.setPlotCoordinates(farmer, coords);
        Test.stopTest();
    }
    
    @IsTest
    static void testSourceSoilSample() {
        String json = '{'
            + '"source":"KRISHITANTRA",'
            + '"testDetails":{"id":"T002","externalId":"EXT2","qrCode":"QR2","sampledAt":"2025-02-01T10:00:00Z"}'
            + '}';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf(json);
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }

    @IsTest
    static void testSourceSoilHealthCardWithRecommendations() {
        String json = '{'
            + '"source":"KRISHITANTRA",'
            + '"testDetails":{"id":"T003","results":{'
            + '  "nitrogen":{"value":"50","unit":"kg/ha"},'
            + '  "potassium":{"value":"20","unit":"kg/ha"}},'
            + '  "recommendations":{'
            + '    "combination2":[{"name":"DAP","quantity":"30","unit":"kg"}],'
            + '    "micronutrient":[{"name":"Zinc","quantity":"5","unit":"kg"}],'
            + '    "soilConditioner":[{"name":"Gypsum","quantity":"10","unit":"kg"}],'
            + '    "reclamation":[{"name":"Lime","value":"100","unit":"kg"}]'
            + '  }'
            + '}}';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf(json);
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }

    @IsTest
    static void testAddressParserEmptyAddress() {
        SoilHealthCardUpdation.AddressParser parser = new SoilHealthCardUpdation.AddressParser();
        SoilHealthCardUpdation.AddressParser parsed = parser.parse('');
    }

    @IsTest
    static void testThrowValidationErrorBranch() {
        // Missing mandatory farmer id and testDetails id
        String json = '{ "source":"KRISHITANTRA", "farmer":{"name":"NoId"}, "testDetails":{} }';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf(json);
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }
    
    @IsTest
    static void testJSONExceptionBranch() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf('{bad'); // invalid JSON
        RestContext.request = req;
        RestContext.response = res;
    
        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }
	
    @IsTest
    static void testDmlExceptionBranch() {
        // Build JSON with farmer missing Name (required)
        String json = '{ "source":"KRISHITANTRA", "farmer":{"id":"FERR"}, "testDetails":{"id":"TERR","sampledAt":"2025-01-01T00:00:00Z"} }';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf(json);
        RestContext.request = req;
        RestContext.response = res;
    
        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }
	
    @IsTest
    static void testGenericExceptionBranch() {
        // bad date format
        String json = '{ "source":"KRISHITANTRA", "testDetails":{"id":"TGEN","sampledAt":"invalid-date"} }';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf(json);
        RestContext.request = req;
        RestContext.response = res;
    
        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }

    @IsTest
    static void testValidateTypesWrongSourceType() {
        String json = '{ "source":123, "farmer":{"id":"F001"}, "testDetails":{"id":"T001","sampledAt":"2025-01-01T00:00:00Z"} }';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf(json);
        RestContext.request = req;
        RestContext.response = res;
    
        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }

    @IsTest
    static void testNormalizeStateAndCountry() {
        System.assertEquals('KA', SoilHealthCardUpdation.normalizeState('Karnataka'));
        System.assertEquals('IN', SoilHealthCardUpdation.normalizeCountry('India'));
    }
    
    @IsTest
    static void testUpsertMethods() {
        String json = '{'
        + '"source":"KRISHITANTRA",'
        + '"testDetails":{'
            + '"id":"ocp-20250605-00001",'
            + '"externalId":null,'
            + '"qrCode":"FARM360|ST|5z5kaZ",'
            + '"sampledAt":"2025-06-05T06:40:48.030Z",'
            + '"completedAt":"2025-08-12T10:14:49.976Z",'
            + '"crop":"beetroot",'
            + '"results":{'
                + '"powerOfHydrogen":{"value":"9.00","unit":null},'
                + '"nitrogen":{"value":"250","unit":"kg/ha"},'
                + '"phosphorus":{"value":"1.00","unit":"kg/ha"},'
                + '"potassium":{"value":"90.0","unit":"kg/ha"},'
                + '"boron":{"value":"0.31","unit":"mg/kg"},'
                + '"iron":{"value":"> 5","unit":"mg/kg"},'
                + '"sulphur":{"value":"0.00","unit":"mg/kg"},'
                + '"copper":{"value":"0.20","unit":"mg/kg"},'
                + '"zinc":{"value":"0.62","unit":"mg/kg"},'
                + '"electricalConductivity":{"value":"1.06","unit":"dS/m"},'
                + '"organicCarbon":{"value":"0.20","unit":"w%"},'
                + '"organicMatter":{"value":"0.34","unit":"kg/ha"},'
                + '"carbonStock":{"value":"0.00","unit":"T/Ha"},'
                + '"bulkDensity":{"value":"1.0","unit":"g/cc"},'
                + '"manganese":{"value":"2","unit":"ppm"},'
                + '"soilHealthIndex":{"value":"0.36","unit":null},'
                + '"soilDepth":{"value":"15","unit":"cm"}'
            + '},'
            + '"recommendations":{'
                + '"combination1":['
                    + '{"name":"DAP","quantity":"360.87","unit":"Kg per Hectare"},'
                    + '{"name":"MOP","quantity":"133.00","unit":"Kg per Hectare"},'
                    + '{"name":"Urea","quantity":"75.64","unit":"Kg per Hectare"}'
                + '],'
                + '"combination2":['
                    + '{"name":"SSP","quantity":"1037.50","unit":"Kg per Hectare"},'
                    + '{"name":"MOP","quantity":"133.00","unit":"Kg per Hectare"},'
                    + '{"name":"Urea","quantity":"216.85","unit":"Kg per Hectare"}'
                + '],'
                + '"combination3":['
                    + '{"name":"TSP","quantity":"360.87","unit":"Kg per Hectare"},'
                    + '{"name":"MOP","quantity":"133.00","unit":"Kg per Hectare"},'
                    + '{"name":"Urea","quantity":"216.85","unit":"Kg per Hectare"}'
                + '],'
                + '"micronutrient":['
                    + '{"name":"Borax","quantity":"10.00","unit":"Kg per Hectare"}'
                + '],'
                + '"soilConditioner":['
                    + '{"name":"FYM / Compost / Manure","quantity":"33.2","unit":"Tonne per Hectare"}'
                + '],'
                + '"reclamation":['
                    + '{"name":"Gypsum Application (ph >8.5)","value":"3000","unit":"Kg per Hectare"}'
                + ']'
            + '},'
            + '"recommendationSource":"State Agricultural Universities"'
        + '},'
        + '"farmer":{'
            + '"id":"66acba9a214d9e0013524693",'
            + '"name":"Murali.An",'
            + '"phone":"+919003663570",'
            + '"address":"309, Bejai - Kapikad Rd, Katlerigudda Bejai, Kapikad, Mangaluru, Karnataka 575003, India"'
        + '},'
        + '"plot":{'
            + '"id":"68413baf2cb2b957afdbce00",'
            + '"plotReferenceCode":"Plot 1",'
            + '"address":"Unnamed Road, Karnataka 591302, India\\n",'
            + '"area":1,'
            + '"areaUnit":"Acre",'
            + '"soilType":"Alluvial",'
            + '"surveyNo":"1/2A",'
            + '"location":{'
                + '"type":"Polygon",'
                + '"coordinates":['
                    + '['
                        + '[74.34405896812677,15.710483955205635],'
                        + '[74.34413943439722,15.709889769833207],'
                        + '[74.34436909854412,15.709929468312456],'
                        + '[74.34426885098219,15.710514293793025],'
                        + '[74.34405896812677,15.710483955205635]'
                    + ']'
                + ']'
            + '}'
        + '},'
        + '"testCentre":{'
            + '"id":"673dbbda80b8cb663c37291a",'
            + '"code":"klonec00157",'
            + '"name":"test testCentre",'
            + '"address":"Polali, Bantwal Taluk"'
        + '}'
        + '}';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/sendLeadSourceDetails';
        req.requestBody = Blob.valueOf(json);
        RestContext.request = req;
        RestContext.response = res;
    
        Test.startTest();
        SoilHealthCardUpdation.doPost();
        Test.stopTest();
    }   
}