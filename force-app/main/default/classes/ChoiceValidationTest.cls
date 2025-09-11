@isTest
public class ChoiceValidationTest {

    @isTest
    static void testValidCropSelection() {
        ChoiceValidation.RequestWrapper req = new ChoiceValidation.RequestWrapper();
        req.cropListUnderDistrict = new List<String>{'Wheat', 'Rice', 'Maize'};
        req.userSelectedCrop = 'Rice'; 

        List<ChoiceValidation.ResponseWrapper> responses = ChoiceValidation.validateInput(
            new List<ChoiceValidation.RequestWrapper>{req}
        );

        System.assertEquals(1, responses.size(), 'One response should be returned');
        System.assertEquals('Rice', responses[0].validationResult, 'Crop should be valid');
    }

    @isTest
    static void testInvalidCropSelection() {
        ChoiceValidation.RequestWrapper req = new ChoiceValidation.RequestWrapper();
        req.cropListUnderDistrict = new List<String>{'Wheat', 'Rice', 'Maize'};
        req.userSelectedCrop = 'Banana'; 

        List<ChoiceValidation.ResponseWrapper> responses = ChoiceValidation.validateInput(
            new List<ChoiceValidation.RequestWrapper>{req}
        );

        System.assertEquals(1, responses.size(), 'One response should be returned');
        System.assertEquals('INVALID_SELECTION', responses[0].validationResult, 'Crop should be invalid');
    }

    @isTest
    static void testNullHandling() {
        ChoiceValidation.RequestWrapper req = new ChoiceValidation.RequestWrapper();
        req.cropListUnderDistrict = null;
        req.userSelectedCrop = null;      

        List<ChoiceValidation.ResponseWrapper> responses = ChoiceValidation.validateInput(
            new List<ChoiceValidation.RequestWrapper>{req}
        );

        System.assertEquals(1, responses.size(), 'One response should be returned');
        System.assertEquals('INVALID_SELECTION', responses[0].validationResult, 'Null input should be invalid');
    }
}