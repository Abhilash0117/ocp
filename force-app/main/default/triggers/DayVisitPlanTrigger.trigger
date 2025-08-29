trigger DayVisitPlanTrigger on Day_Visit_Plan__c (before insert, before update) {
    //DayVisitPlanHelper.validateUniqueDayVisitPlan(Trigger.new, Trigger.isInsert);
    SObject_Trigger_Control__mdt triggerConfig = SObject_Trigger_Control__mdt.getInstance('Day_Visit_Plan');
    System.debug('triggerConfig:: ' + triggerConfig);

    if (triggerConfig != null && triggerConfig.Trigger_Status__c) {
        DayVisitPlanHelper.getInstance().validateUniqueDayVisitPlan(Trigger.new, Trigger.isInsert);
    }

}