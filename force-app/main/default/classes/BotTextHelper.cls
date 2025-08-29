public with sharing class BotTextHelper {

   public class Request {
        @InvocableVariable(required=true)
        public String textKey;

        @InvocableVariable
        public String userLocale;

        @InvocableVariable
        public String mergeFieldsJson;
    }

    public class Response {
        @InvocableVariable
        public String localizedMessage;
    }

    @InvocableMethod(label='Get Localized Bot Message')
    public static List<Response> getLocalizedMessages(List<Request> requests) {
        List<Response> results = new List<Response>();

        for (Request req : requests) {
            Response res = new Response();

            try {
                Map<String, String> mergeFields = new Map<String, String>();
                if (String.isNotBlank(req.mergeFieldsJson)) {
                    mergeFields = (Map<String, String>) JSON.deserializeUntyped(req.mergeFieldsJson);
                }

                String message = BotTranslationService.getLocalizedMessage(
                    req.textKey,
                    req.userLocale != null ? req.userLocale : 'en_US',
                    mergeFields
                );

                res.localizedMessage = String.isNotBlank(message) ? message : '⚠ Translation not available.';
            } catch (Exception e) {
                res.localizedMessage = '⚠ Error: ' + e.getMessage();
                System.debug('Translation Error: ' + e.getMessage());
            }

            results.add(res);
        }

        return results;
    }

}