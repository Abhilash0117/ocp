public with sharing class PlotFertilizerParameterRecords_contrlr2 {
   @AuraEnabled(cacheable=true)
    public static TrialPlotDataWrapper getTrialPlotData(Id trialId) {

        if (trialId == null) {
            throw new AuraHandledException('Trial ID is missing.');
        }

        System.debug('Received trialId = ' + trialId);
        
        Trial__c trial = [
            SELECT Id, Name, Type__c
            FROM Trial__c
            WHERE Id = :trialId
            LIMIT 1
        ];

        List<Plot_Treatment__c> plots;

        
        if (trial.Type__c == 'Government' || trial.Type__c == 'Partner Companies') {
            plots = [
                SELECT Id, Name
                FROM Plot_Treatment__c
                WHERE Type__c = 'Government'
            ];
        } else {
            plots = new List<Plot_Treatment__c>();
        }

        List<Fertilizer__c> fertilizers = [
            SELECT Id, Name, Type__c
            FROM Fertilizer__c
        ];

        List<Parameter__c> parameters = [
            SELECT Id, Name
            FROM Parameter__c
        ];

        return new TrialPlotDataWrapper(plots, fertilizers, parameters);
    }
   @AuraEnabled(cacheable=true)
public static String getTrialType(Id trialId) {
    if (trialId == null) {
        throw new AuraHandledException('Trial ID is null.');
    }

    Trial__c trial = [
        SELECT Type__c,Status_of_Demo_Trial__c
        FROM Trial__c
        WHERE Id = :trialId
        LIMIT 1
    ];

    if (trial.Type__c == null) {
        throw new AuraHandledException('Trial Type__c is null.');
    }

    return trial.Type__c;
}


    public class TrialPlotDataWrapper {
        @AuraEnabled public List<Plot_Treatment__c> plots;
        @AuraEnabled public List<Fertilizer__c> fertilizers;
        @AuraEnabled public List<Parameter__c> parameters;

        public TrialPlotDataWrapper(List<Plot_Treatment__c> plots, List<Fertilizer__c> fertilizers, List<Parameter__c> parameters) {
            this.plots = plots;
            this.fertilizers = fertilizers;
            this.parameters = parameters;
        }
    }

    @AuraEnabled
    public static void saveFertilizerApplications(List<Plot_Fertilizer_Application__c> applications) {
        if (applications == null || applications.isEmpty()) return;
        insert applications;
    }

    @AuraEnabled
    public static void saveParameterApplications(List<Plot_Parameter_Application__c> applications) {
        if (applications == null || applications.isEmpty()) return;
        insert applications;
    }

 @AuraEnabled
public static Id createTrialUsage(Id trialId, Date recordDate) {
    if (trialId == null) {
        throw new AuraHandledException('Trial ID cannot be null.');
    }

    String formattedDate = recordDate.format();
    String trialName = '';

    try {
        List<Trial_Usage__c> existing = [
            SELECT Id 
            FROM Trial_Usage__c 
            WHERE Trial__c = :trialId 
            AND Record_Date__c = :recordDate
            LIMIT 1
        ];

        Trial__c trialRecord = [SELECT Name,Status_of_Demo_Trial__c FROM Trial__c WHERE Id = :trialId LIMIT 1];
        trialName = trialRecord.Name;

        if (!existing.isEmpty()) {
            throw new AuraHandledException(
                'A Trial Usage with date ' + formattedDate +
                ' is already existing on Trial "' + trialName + '".'
            );
        }
        Trial_Usage__c tu = new Trial_Usage__c(
            Trial__c = trialId,
            Record_Date__c = recordDate
        );
        insert tu;

        if (trialRecord.Status_of_Demo_Trial__c == 'Proposal') {
            trialRecord.Status_of_Demo_Trial__c = 'Ongoing';
            update trialRecord;
        }

        return tu.Id;

    } catch (Exception e) {
        throw new AuraHandledException(
            'A Trial Usage with date "' +formattedDate+  '" is already existing on Trial ' + trialName + '. ' 
        );
    }
}


    

}