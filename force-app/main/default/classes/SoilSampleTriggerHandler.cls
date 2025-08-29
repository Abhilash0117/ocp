public with sharing class SoilSampleTriggerHandler {
    private static SoilSampleTriggerHandler soilsample;
    
    private SoilSampleTriggerHandler() {
    }
    
    public static SoilSampleTriggerHandler getInstance() {
        if (soilsample == null) {
            soilsample = new SoilSampleTriggerHandler();
        }
        return soilsample;
    }
    
    public void beforeInsert(List<Soil_Sample__c> newSamples) {
        validateSixMonthRule(newSamples);
    }
    
    private void validateSixMonthRule(List<Soil_Sample__c> newSamples) {
        Set<Id> farmlandIds = new Set<Id>();
        for (Soil_Sample__c sample : newSamples) {
            if (sample.Farmland__c != null) {
                farmlandIds.add(sample.Farmland__c);
            }
        }
        
        if (farmlandIds.isEmpty()) return;
        
        // Query most recent sample date for each farmland in bulk
        Map<Id, Date> mostRecentSampleDates = new Map<Id, Date>();
        
        List<AggregateResult> arResult = [
            SELECT Farmland__c, MAX(CreatedDate) lastDate
            FROM Soil_Sample__c 
            WHERE Farmland__c IN :farmlandIds
            GROUP BY Farmland__c
        ];
        for (AggregateResult ar : arResult) {
            Datetime lastDatetime = (Datetime)ar.get('lastDate');
            mostRecentSampleDates.put(
                (Id)ar.get('Farmland__c'), 
                Date.newInstance(
                    lastDatetime.year(), 
                    lastDatetime.month(), 
                    lastDatetime.day()
                )
            );
        }
        
        // Check new samples against the 6-month rule
        for (Soil_Sample__c sample : newSamples) {
            if (sample.Farmland__c == null) continue;
            
            Date lastSampleDate = mostRecentSampleDates.get(sample.Farmland__c);
            if (lastSampleDate == null) continue;
            
            Date sixMonthsLater = lastSampleDate.addMonths(6);
            
            if (System.today() < sixMonthsLater) {
                sample.addError('Soil Sample should not be created within 6 months of the last sample. ' +
                              'Last sample was taken on ' + lastSampleDate.format() + 
                              '. Next available date: ' + sixMonthsLater.format());
            }
        }
    }
}