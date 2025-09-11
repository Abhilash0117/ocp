@isTest
public class BotTranslationServiceTest {
    
    @isTest
    static void testWithoutMergeFields() {
        String result = BotTranslationService.getLocalizedMessage(
            'GREETING',
            'en_US',
            null
        );
        
        System.assertEquals('Default message for GREETING [en_US]', result);
    }
    
    @isTest
    static void testWithMergeFields() {
        Map<String, String> mergeData = new Map<String, String>{
            'Name' => 'Alice',
            'Day'  => 'Monday'
        };
        
        String result = BotTranslationService.getLocalizedMessage(
            'WELCOME {Name}, today is {Day}',
            'fr_FR',
            mergeData
        );
        
        System.assertEquals(
            'Default message for WELCOME Alice, today is Monday [fr_FR]',
            result
        );
    }
    
    @isTest
    static void testWithEmptyMergeFields() {
        Map<String, String> emptyMap = new Map<String, String>();
        
        String result = BotTranslationService.getLocalizedMessage(
            'FAREWELL',
            'de_DE',
            emptyMap
        );
        
        System.assertEquals('Default message for FAREWELL [de_DE]', result);
    }
}