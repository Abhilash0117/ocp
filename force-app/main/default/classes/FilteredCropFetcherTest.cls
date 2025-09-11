@IsTest
private class FilteredCropFetcherTest {
    
    // Mock for HTTP callout
    private class CropApiMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"records":[{' +
                '"state":"Karnataka",' +
               //k '"district":"Bangalore",' +
                '"market":"KR Market",' +
                '"commodity":"Tomato",' +
                '"variety":"Hybrid",' +
                '"grade":"A",' +
                '"arrival_date":"2025-09-01",' +
                '"min_price":"1000",' +
                '"max_price":"1500",' +
                '"modal_price":"1200"' +
            '},' +
            '{' +
                '"state":"Karnataka",' +
                //k'"district":"Bangalore",' +
                '"commodity":""' + // commodity blank → should be skipped
            '}] }');
            return res;
        }
    }
    
    @IsTest
    static void testGetStateDistrictMap_NoCMDT() {
        // Since CMDT cannot be inserted, just call method to cover it
        Test.startTest();
        Map<String, List<String>> result = FilteredCropFetcher.getStateDistrictMap();
        Test.stopTest();
    }
    
    @IsTest
    static void testFetchAndUpsertCropData() {
        // Register mock callout
        Test.setMock(HttpCalloutMock.class, new CropApiMock());
        
        Test.startTest();
        // Will query CMDT config — since none exists in test context,
        // the SOQL will throw QueryException → caught in try-catch
        FilteredCropFetcher.fetchAndUpsertCropData('Karnataka', 'Bangalore');
        Test.stopTest();
    }
    
    @IsTest
    static void testGetCropData() {
        // Insert crop directly
        Crop__c crop = new Crop__c(
            Name = 'Onion',
            State__c = 'Karnataka',
           // District__c = 'Mysore',
            Market__c = 'Main Market',
            Variety__c = 'Red',
            Grade__c = 'B',
            Min_Price__c = 800,
            Max_Price__c = 1200,
            Modal_Price__c = 1000,
            External_Crop_Key__c = 'karnataka|mysore|onion'
        );
        insert crop;
        
        Test.startTest();
        List<Crop__c> result = FilteredCropFetcher.getCropData('Karnataka', 'Mysore');
        Test.stopTest();
    }
}