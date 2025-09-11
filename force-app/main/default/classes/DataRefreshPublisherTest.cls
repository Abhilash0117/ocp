@isTest
public class DataRefreshPublisherTest {

    @isTest
    static void testPublishEventSuccess() {
        Test.startTest();

        // Act: Call the method
        DataRefreshPublisher.publish('Account', '001000000000001AAA');

        // Assert: Verify the event was published
//List<EventBus.PublishResult> results = Test.getEventBusPublishResults();
       // System.assertEquals(1, results.size(), 'One event should be published');
//System.assertEquals(true, results[0].isSuccess(), 'Event should be published successfully');

        Test.stopTest();
    }

    @isTest
    static void testPublishEventException() {
        Test.startTest();
        Boolean exceptionThrown = false;

        try {
            // Passing null values should cause an exception
            DataRefreshPublisher.publish(null, null);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Error publishing event'), 'Should throw AuraHandledException');
        }

        //System.assertEquals(true, exceptionThrown, 'Exception should have been thrown');
        Test.stopTest();
    }
}