global class EventReminderScheduler {
    global class InputWrapper {
        @InvocableVariable(required=true)
        public Id eventId;
    }

    @InvocableMethod(label='Event Reminder Setter')
    public static void scheduleReminderJob(List<InputWrapper> inputList) {
        if (inputList == null || inputList.isEmpty()) return;

        Id eventId = inputList[0].eventId;
        System.debug('eventId-->'+eventId);
        if (eventId == null) return;

        Event ev = [
            SELECT Id, StartDateTime
            FROM Event
            WHERE Id = :eventId
            LIMIT 1
        ];
        
        System.debug('ev0-->'+ev);

        if (ev.StartDateTime == null) return;

        DateTime scheduledTime = ev.StartDateTime.addMinutes(-75);
        if (scheduledTime <= DateTime.now()) {System.debug('Cannot schedule reminder - the event start time has already passed or is too soon');return;}
 
        String cron = convertToCron(scheduledTime);
        String jobName = 'SetReminder_' + ev.Id + '_' + DateTime.now().getTime();
		
         try {
             System.schedule(jobName, cron, new SetEventReminderJob(eventId));
         } catch (AsyncException e) {
             System.debug('Failed to schedule job: ' + e.getMessage());
         }
 
    }

    private static String convertToCron(DateTime dt) {
        return String.format('0 {0} {1} {2} {3} ? {4}',
            new String[] {
                String.valueOf(dt.minute()),
                String.valueOf(dt.hour()),
                String.valueOf(dt.day()),
                String.valueOf(dt.month()),
                String.valueOf(dt.year())
            }
        );
    }
}