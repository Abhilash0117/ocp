public with sharing class ChoiceValidation {

    public class RequestWrapper {
        @InvocableVariable(required=true)
        public List<String> cropListUnderDistrict; // Valid crop list

        @InvocableVariable(required=true)
        public String userSelectedCrop; // User input
    }

    public class ResponseWrapper {
        @InvocableVariable
        public String validationResult; // Either the valid crop name or "INVALID_SELECTION"
    }

    @InvocableMethod
    public static List<ResponseWrapper> validateInput(List<RequestWrapper> requests) {
        List<ResponseWrapper> responses = new List<ResponseWrapper>();

        for (RequestWrapper req : requests) {
            ResponseWrapper res = new ResponseWrapper();

            if (isCropValid(req.cropListUnderDistrict, req.userSelectedCrop)) {
                res.validationResult = req.userSelectedCrop;
            } else {
                res.validationResult = 'INVALID_SELECTION';
            }

            responses.add(res);
        }
        return responses;
    }

    // Helper method for case-insensitive list check
    private static Boolean isCropValid(List<String> cropList, String userInput) {
        if (cropList == null || userInput == null) {
            return false;
        }
        for (String crop : cropList) {
            if (crop != null && crop.trim().toLowerCase() == userInput.trim().toLowerCase()) {
                return true;
            }
        }
        return false;
    }
}