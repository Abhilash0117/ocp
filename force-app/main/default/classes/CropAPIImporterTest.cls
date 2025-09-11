/**
* Author: Indu C R
*/

@isTest
private class CropAPIImporterTest {

    // Mock response class for testing
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private Integer statusCode;
        private String body;
        
        public MockHttpResponseGenerator(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(statusCode);
            res.setBody(body);
            return res;
        }
    }

    // Test successful API call with valid response
    @isTest
    static void testImportCropsFromAPI_Success() {
        // Mock the HTTP callout
        String mockResponse = '{"records": [' +
            '{"state":"Karnataka","district":"Bangalore","market":"KR Market","commodity":"Tomato","variety":"Local","grade":"A","arrival_date":"01/06/2025","min_price":"1000","max_price":"2000","modal_price":"1500"},' +
            '{"state":"Maharashtra","district":"Pune","market":"APMC","commodity":"Onion","variety":"Nashik","grade":"B","arrival_date":"02/06/2025","min_price":"800","max_price":"1800","modal_price":"1200"}' +
            ']}';
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, mockResponse));
        
        // Call the method
        CropAPIImporter.importCropsFromAPI();
        Test.stopTest();
    }

    // Test API call failure
    @isTest
    static void testImportCropsFromAPI_Failure() {
        Test.startTest();
        
        // Mock HTTP failure
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(500, 'Server Error'));
        
        // Call the method
        CropAPIImporter.importCropsFromAPI();
        Test.stopTest();
    }

    // Test empty response
    @isTest
    static void testImportCropsFromAPI_EmptyResponse() {
        Test.startTest();
        
        // Mock empty response
        String mockResponse = '{"records": []}';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, mockResponse));
        
        // Call the method
        CropAPIImporter.importCropsFromAPI();
        Test.stopTest();
    }

    // Test invalid JSON response
    @isTest
    static void testImportCropsFromAPI_InvalidJSON() {
        Test.startTest();
        
        // Mock invalid JSON response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, 'Invalid JSON'));
        
        // Call the method
        CropAPIImporter.importCropsFromAPI();
        Test.stopTest();
    }

    // Test with null commodity records (should be skipped)
    @isTest
    static void testImportCropsFromAPI_NullCommodity() {
        Test.startTest();
        
        // Mock response with null commodity
        String mockResponse = '{"records": [' +
            '{"state":"Karnataka","district":"Bangalore","market":"KR Market","commodity":null,"variety":"Local","grade":"A","arrival_date":"01/06/2025","min_price":"1000","max_price":"2000","modal_price":"1500"},' +
            '{"state":"Maharashtra","district":"Pune","market":"APMC","commodity":"","variety":"Nashik","grade":"B","arrival_date":"02/06/2025","min_price":"800","max_price":"1800","modal_price":"1200"}' +
            ']}';
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, mockResponse));
        
        // Call the method
        CropAPIImporter.importCropsFromAPI();
        Test.stopTest();
    }

    // Test the CropRecordProcessor queueable job
    @isTest
    static void testCropRecordProcessor() {
        // Create test crop records
        List<CropAPIWrapper.CropRecord> testRecords = new List<CropAPIWrapper.CropRecord>();
        
        CropAPIWrapper.CropRecord rec1 = new CropAPIWrapper.CropRecord();
        rec1.state = 'Karnataka';
        rec1.district = 'Bangalore';
        rec1.market = 'KR Market';
        rec1.commodity = 'Tomato';
        rec1.variety = 'Local';
        rec1.grade = 'A';
        rec1.arrival_date = '01/06/2025';
        rec1.min_price = '1000';
        rec1.max_price = '2000';
        rec1.modal_price = '1500';
        testRecords.add(rec1);
        
        CropAPIWrapper.CropRecord rec2 = new CropAPIWrapper.CropRecord();
        rec2.state = 'Maharashtra';
        rec2.district = 'Pune';
        rec2.market = 'APMC';
        rec2.commodity = 'Onion';
        rec2.variety = 'Nashik';
        rec2.grade = 'B';
        rec2.arrival_date = '02/06/2025';
        rec2.min_price = '800';
        rec2.max_price = '1800';
        rec2.modal_price = '1200';
        testRecords.add(rec2);
        
        Test.startTest();
        
        // Execute the queueable job
        System.enqueueJob(new CropRecordProcessor(testRecords, 0));
        
        Test.stopTest();
    }

    // Test CropRecordProcessor with empty records
    @isTest
    static void testCropRecordProcessor_EmptyRecords() {
        Test.startTest();
        
        // Execute with empty records
        System.enqueueJob(new CropRecordProcessor(new List<CropAPIWrapper.CropRecord>(), 0));
        
        Test.stopTest();
    }

    // Test CropRecordProcessor with invalid data
    @isTest
    static void testCropRecordProcessor_InvalidData() {
        List<CropAPIWrapper.CropRecord> testRecords = new List<CropAPIWrapper.CropRecord>();
        
        // Record with null commodity (should be skipped)
        CropAPIWrapper.CropRecord rec1 = new CropAPIWrapper.CropRecord();
        rec1.commodity = null;
        testRecords.add(rec1);
        
        // Record with empty commodity (should be skipped)
        CropAPIWrapper.CropRecord rec2 = new CropAPIWrapper.CropRecord();
        rec2.commodity = '';
        testRecords.add(rec2);
        
        Test.startTest();
        
        // Execute the queueable job
        System.enqueueJob(new CropRecordProcessor(testRecords, 0));
        
        Test.stopTest();
    }

    // Test CropRecordProcessor with invalid decimal values
    @isTest
    static void testCropRecordProcessor_InvalidDecimals() {
        List<CropAPIWrapper.CropRecord> testRecords = new List<CropAPIWrapper.CropRecord>();
        
        CropAPIWrapper.CropRecord rec1 = new CropAPIWrapper.CropRecord();
        rec1.state = 'Karnataka';
        rec1.district = 'Bangalore';
        rec1.market = 'KR Market';
        rec1.commodity = 'Tomato';
        rec1.variety = 'Local';
        rec1.grade = 'A';
        rec1.arrival_date = '01/06/2025';
        rec1.min_price = 'INVALID'; // Invalid decimal
        rec1.max_price = '2000';
        rec1.modal_price = '1500';
        testRecords.add(rec1);
        
        Test.startTest();
        
        // Execute the queueable job
        System.enqueueJob(new CropRecordProcessor(testRecords, 0));
        
        Test.stopTest();
    }
}