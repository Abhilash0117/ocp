public class BotTranslationService {
    public static String getLocalizedMessage(String textKey, String userLocale, Map<String, String> mergeFields) {
        // Example: Look up translation from CMDT by textKey and locale
        String messageTemplate = 'Default message for ' + textKey + ' [' + userLocale + ']';

        // Example merge behavior
        if (mergeFields != null) {
            for (String key : mergeFields.keySet()) {
                messageTemplate = messageTemplate.replace('{' + key + '}', mergeFields.get(key));
            }
        }

        return messageTemplate;
    }

}