/**
 * @author   Umesh Dadhaniya
 * @date     28-Aug-2025
 * @description  Trigger on Farmer__c to handle before insert events.
 */
trigger TriggerOnFarmer on Farmer__c (before insert, after insert) {
    try{
        SObject_Trigger_Control__mdt triggerConfig = SObject_Trigger_Control__mdt.getInstance('Farmer');
        System.debug('triggerConfig:: ' + triggerConfig);
        if(triggerConfig != null && triggerConfig.Trigger_Status__c) {
            
            TriggerOnFarmerHandler handlerInstance = TriggerOnFarmerHandler.getInstance();
            
            if(Trigger.isBefore && Trigger.isInsert){
                handlerInstance.beforInsert(Trigger.new);
            }
            if(Trigger.isAfter && Trigger.isInsert){
                handlerInstance.afterInsert(Trigger.new);
            }
        }
    }catch(Exception ex){
        System.debug('Error in TriggerOnFarmer: ' + ex.getMessage() + ' at line: ' + ex.getLineNumber());
    }
}