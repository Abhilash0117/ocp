public class FertilizerUsageWrapper {
    @AuraEnabled public Fertilizer__c fertilizer;
    @AuraEnabled public Fertilizer_Usage__c usage;

    public FertilizerUsageWrapper(Fertilizer__c fert, Fertilizer_Usage__c usageRecord) {
        this.fertilizer = fert;
        this.usage = usageRecord;
    }
}