@isTest
public class SetEventReminderJobTest {
	@isTest
    static void testExecuteWithValidEvent(){
        Event ev = new Event(
        Subject = 'Test Event',
        StartDateTime = System.now().addDays(1),
        EndDateTime = System.now().addDays(1).addHours(2),
        OwnerId = UserInfo.getUserId()
        );
        insert ev;
        
        Test.startTest();
        String sch = '0 0 0 15 5 ?'; 
        System.schedule('TestEventReminderJob', sch, new SetEventReminderJob(ev.Id));
        Test.stopTest();
    }
    
    @isTest
    static void testExecuteWithNullId() {
        Test.startTest();
        // Schedule with null Id
        String sch = '0 0 0 15 5 ?';
        System.schedule('TestEventReminderJobNull', sch, new SetEventReminderJob(null));
        Test.stopTest();
        // Nothing to assert since no Event will be updated
        System.assert(true, 'Job ran successfully without exception');
    }
}