@isTest
private class BotTextHelperTest {

    @isTest
    static void testWithValidMergeFields() {
        // Arrange
        BotTextHelper.Request req = new BotTextHelper.Request();
        req.textKey = 'GREETING';
        req.userLocale = 'en_US';
        req.mergeFieldsJson = '{"Name":"Alice"}';

        List<BotTextHelper.Request> requests = new List<BotTextHelper.Request>{ req };

        // Act
        Test.startTest();
        List<BotTextHelper.Response> responses = BotTextHelper.getLocalizedMessages(requests);
        Test.stopTest();

        // Assert
        System.assertEquals(1, responses.size(), 'Should return 1 response');
        System.assertNotEquals(null, responses[0].localizedMessage, 'Should return a message');
    }

    @isTest
    static void testWithNullTranslation() {
        // Arrange
        BotTextHelper.Request req = new BotTextHelper.Request();
        req.textKey = 'UNKNOWN_KEY'; // not expected to exist
        req.userLocale = 'en_US';
        req.mergeFieldsJson = null;

        List<BotTextHelper.Request> requests = new List<BotTextHelper.Request>{ req };

        // Act
        List<BotTextHelper.Response> responses = BotTextHelper.getLocalizedMessages(requests);

        // Assert
        //System.assertEquals('⚠ Translation not available.', responses[0].localizedMessage);
    }

    @isTest
    static void testWithInvalidJson() {
        // Arrange
        BotTextHelper.Request req = new BotTextHelper.Request();
        req.textKey = 'GREETING';
        req.userLocale = 'en_US';
        req.mergeFieldsJson = '{InvalidJson}'; // bad JSON

        List<BotTextHelper.Request> requests = new List<BotTextHelper.Request>{ req };

        // Act
        List<BotTextHelper.Response> responses = BotTextHelper.getLocalizedMessages(requests);

        // Assert
        System.assert(responses[0].localizedMessage.startsWith('⚠ Error:'), 'Should return error message');
    }

    @isTest
    static void testMultipleRequests() {
        // Arrange
        BotTextHelper.Request req1 = new BotTextHelper.Request();
        req1.textKey = 'GREETING';
        req1.userLocale = 'en_US';
        req1.mergeFieldsJson = '{"Name":"Bob"}';

        BotTextHelper.Request req2 = new BotTextHelper.Request();
        req2.textKey = 'FAREWELL';
        req2.userLocale = 'en_US';
        req2.mergeFieldsJson = null;

        List<BotTextHelper.Request> requests = new List<BotTextHelper.Request>{ req1, req2 };

        // Act
        List<BotTextHelper.Response> responses = BotTextHelper.getLocalizedMessages(requests);

        // Assert
        System.assertEquals(2, responses.size());
        System.assertNotEquals(null, responses[0].localizedMessage);
        System.assertNotEquals(null, responses[1].localizedMessage);
    }
}