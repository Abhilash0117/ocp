trigger SoilSampleTriggers on Soil_Sample__c (before insert) {
    
    SObject_Trigger_Control__mdt triggerConfig = SObject_Trigger_Control__mdt.getInstance('Soil_Sample');
    
    if (triggerConfig != null && triggerConfig.Trigger_Status__c) {
        SoilSampleTriggerHandler.getInstance().beforeInsert(Trigger.new);
    }
}