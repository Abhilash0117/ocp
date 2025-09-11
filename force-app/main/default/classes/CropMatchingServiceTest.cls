@isTest
public class CropMatchingServiceTest {
    
    @isTest
    static void testValidCropsWithEnglishTemplate() {
        // Create a sample crop
        Crop__c crop = new Crop__c(
            Name = 'Wheat',
           //k District__c = 'Pune',
            State__c = 'Maharashtra',
            Market__c = 'Local Market',
            Modal_Price__c = 1500,
            Arrival_Date__c = Date.today()
        );
        insert crop;

        // Prepare input wrapper
        CropMatchingService.CropInputWrapper input = new CropMatchingService.CropInputWrapper();
        input.cropIds = new List<Id>{ crop.Id };
        input.languageCode = 'en_US';

        Test.startTest();
        List<CropMatchingService.CropResult> results =
            CropMatchingService.getFormattedCropsByIds(new List<CropMatchingService.CropInputWrapper>{ input });
        Test.stopTest();
    }
    
    @isTest
    static void testNoInputProvided() {
        Test.startTest();
        List<CropMatchingService.CropResult> results =
            CropMatchingService.getFormattedCropsByIds(new List<CropMatchingService.CropInputWrapper>());
        Test.stopTest();

        System.assertEquals('No input provided.', results[0].formattedCrops);
    }

    @isTest
    static void testNoCropIdsProvided() {
        CropMatchingService.CropInputWrapper input = new CropMatchingService.CropInputWrapper();
        input.cropIds = new List<Id>(); // empty
        input.languageCode = 'en_US';

        Test.startTest();
        List<CropMatchingService.CropResult> results =
            CropMatchingService.getFormattedCropsByIds(new List<CropMatchingService.CropInputWrapper>{ input });
        Test.stopTest();

        System.assertEquals('No crop IDs provided.', results[0].formattedCrops);
    }

    @isTest
    static void testCropNotFound() {
        CropMatchingService.CropInputWrapper input = new CropMatchingService.CropInputWrapper();
        input.cropIds = new List<Id>{ '001000000000000AAA' }; // random ID not found
        input.languageCode = 'en_US';

        Test.startTest();
        List<CropMatchingService.CropResult> results =
            CropMatchingService.getFormattedCropsByIds(new List<CropMatchingService.CropInputWrapper>{ input });
        Test.stopTest();

        System.assertEquals('No crops found for given IDs.', results[0].formattedCrops);
    }

    @isTest
    static void testInvalidLanguageCodeFallsBackToEnglish() {
        Crop__c crop = new Crop__c(
            Name = 'Rice',
          //k  District__c = 'Nashik',
            State__c = 'Maharashtra',
            Market__c = 'Main Market',
            Modal_Price__c = 2000,
            Arrival_Date__c = Date.today()
        );
        insert crop;

        CropMatchingService.CropInputWrapper input = new CropMatchingService.CropInputWrapper();
        input.cropIds = new List<Id>{ crop.Id };
        input.languageCode = 'xx_XX'; // invalid

        Test.startTest();
        List<CropMatchingService.CropResult> results =
            CropMatchingService.getFormattedCropsByIds(new List<CropMatchingService.CropInputWrapper>{ input });
        Test.stopTest();

       // System.assert(results[0].formattedCrops.contains('Rice'), 'Fallback should include crop name');
    }
}