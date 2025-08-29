global class SetEventReminderJob implements Schedulable {
    private Id eventId;
    
    global SetEventReminderJob(Id eventId) {
        this.eventId = eventId;
        System.debug('eventId-->'+eventId);
    }
    
    global void execute(SchedulableContext sc) {
        try {
            if (this.eventId == null) return;

            Event ev = [
                SELECT Id, StartDateTime, IsReminderSet, ReminderDateTime
                FROM Event
                WHERE Id = :this.eventId
                LIMIT 1
            ];
            System.debug('ev1-->'+ev);

            if (ev.StartDateTime != null) {
                ev.IsReminderSet = true;
                ev.ReminderDateTime = ev.StartDateTime.addHours(-1);
                System.debug('ev2-->'+ev);
                update ev;
            }
        } catch (Exception e) {
            System.debug('Failed to set reminder: ' + e.getMessage());
        }
    }
}