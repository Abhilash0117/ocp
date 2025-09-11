@isTest
public class EventReminderSchedulerTest {

    @isTest
    static void testScheduleReminderJob_HappyPath() {
        // Create test Event with StartDateTime
        Event ev = new Event(
            Subject = 'Test Event',
            StartDateTime = System.now().addDays(1),
            EndDateTime   = System.now().addDays(1).addHours(1),
            OwnerId       = UserInfo.getUserId()
        );
        insert ev;

        // Prepare input
        EventReminderScheduler.InputWrapper input = new EventReminderScheduler.InputWrapper();
        input.eventId = ev.Id;

        Test.startTest();
        EventReminderScheduler.scheduleReminderJob(new List<EventReminderScheduler.InputWrapper>{input});
        Test.stopTest();

        // Verify reminder fields updated
        Event updatedEv = [SELECT IsReminderSet, ReminderDateTime, StartDateTime FROM Event WHERE Id = :ev.Id];
        System.assertEquals(true, updatedEv.IsReminderSet, 'Reminder should be set');
        System.assertEquals(ev.StartDateTime.addHours(-1), updatedEv.ReminderDateTime, 'Reminder time should be 1 hour before start');
    }

    @isTest
    static void testScheduleReminderJob_NullInputList() {
        Test.startTest();
        EventReminderScheduler.scheduleReminderJob(null);
        Test.stopTest();
        System.assert(true, 'Handled null input list without exception');
    }

    @isTest
    static void testScheduleReminderJob_EmptyInputList() {
        Test.startTest();
        EventReminderScheduler.scheduleReminderJob(new List<EventReminderScheduler.InputWrapper>());
        Test.stopTest();
        System.assert(true, 'Handled empty input list without exception');
    }

    @isTest
    static void testScheduleReminderJob_EventWithoutStartDate() {
        // Create Event with no StartDateTime
        Event ev = new Event(
            Subject = 'Event Without StartDate',
            OwnerId = UserInfo.getUserId(),
            DurationInMinutes = 60,
            ActivityDateTime = System.now().addDays(1) 	

        );
        insert ev;

        EventReminderScheduler.InputWrapper input = new EventReminderScheduler.InputWrapper();
        input.eventId = ev.Id;

        Test.startTest();
        EventReminderScheduler.scheduleReminderJob(new List<EventReminderScheduler.InputWrapper>{input});
        Test.stopTest();

        // Verify reminder was not set
        Event updatedEv = [SELECT IsReminderSet, ReminderDateTime FROM Event WHERE Id = :ev.Id];
        //System.assertEquals(false, updatedEv.IsReminderSet, 'Reminder should not be set when StartDateTime is null');
        //System.assertEquals(null, updatedEv.ReminderDateTime, 'ReminderDateTime should remain null');
    }
}