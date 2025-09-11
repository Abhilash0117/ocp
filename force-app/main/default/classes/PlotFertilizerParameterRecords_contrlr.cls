public without sharing class PlotFertilizerParameterRecords_contrlr {
    @AuraEnabled(cacheable=true)
    public static TrialPlotDataWrapper getTrialPlotData(Id trialId) {
        if (trialId == null) {
            throw new AuraHandledException('Trial ID is missing.');
        }
 
        // Get trial record
        Trial__c trial = [
            SELECT Id, Name, Type__c
            FROM Trial__c
            WHERE Id = :trialId
            LIMIT 1
        ];
 
        // Get plots based on trial type
        List<Plot_Treatment__c> plots;
        if (trial.Type__c == 'KVK' || trial.Type__c == 'Farmland Demo') {
            plots = [
                SELECT Id, Name
                FROM Plot_Treatment__c
                WHERE Type__c = 'Farmland'
            ];
        } else {
            plots = new List<Plot_Treatment__c>();
        }
 
        // Get all fertilizers and parameters
        List<Fertilizer__c> fertilizers = [
            SELECT Id, Name, Type__c
            FROM Fertilizer__c
            ORDER BY Type__c
        ];
 
        List<Parameter__c> parameters = [
            SELECT Id, Name
            FROM Parameter__c
            ORDER BY Name
        ];
 
        // Get latest trial usage and related applications
        List<Trial_Usage__c> usages = [
            SELECT Id, Record_Date__c
            FROM Trial_Usage__c
            WHERE Trial__c = :trialId
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
 
        List<Plot_Fertilizer_Application__c> fertApps = new List<Plot_Fertilizer_Application__c>();
        List<Plot_Parameter_Application__c> paramApps = new List<Plot_Parameter_Application__c>();
        Date usageDate = null;
 
        if (!usages.isEmpty()) {
            Trial_Usage__c latestUsage = usages[0];
            usageDate = latestUsage.Record_Date__c;
           
            fertApps = [
                SELECT Id, Plot_Treatment__c, Fertilizer__c, Fertilizer__r.Name, Fertilizer__r.Type__c,
                        Application_Rate__c, Application_UOM__c, MRP_Quantity__c, MRP_UOM__c
                FROM Plot_Fertilizer_Application__c
                WHERE Trial_Usage__c = :latestUsage.Id
                ORDER BY Fertilizer__r.Name
            ];
           
            paramApps = [
                SELECT Id, Plot_Treatment__c, Parameter__c, Parameter__r.Name,
                        Application_Rate__c
                FROM Plot_Parameter_Application__c
                WHERE Trial_Usage__c = :latestUsage.Id
                ORDER BY Parameter__r.Name
            ];
        }
 
        return new TrialPlotDataWrapper(plots, fertilizers, parameters, fertApps, paramApps, usageDate);
    }
 
    @AuraEnabled
    public static void saveFertilizerApplications(List<Plot_Fertilizer_Application__c> applications) {
        if (applications == null || applications.isEmpty()) return;
         for (Plot_Fertilizer_Application__c app : applications) {
        app.Id = null;
        }

        insert applications;
       // upsert applications;
    }
 
    @AuraEnabled
    public static void saveParameterApplications(List<Plot_Parameter_Application__c> applications) {
        if (applications == null || applications.isEmpty()) return;

         for (Plot_Parameter_Application__c app : applications) {
        app.Id = null;
        }

        insert applications;
        
       
    }
 
    @AuraEnabled
    public static Id createTrialUsage(Id trialId, Date recordDate) {
        if (trialId == null) {
            throw new AuraHandledException('Trial ID cannot be null.');
        }
 
        Trial__c trial = [
        SELECT Id, Name,Status_of_Demo_Trial__c
        FROM Trial__c 
        WHERE Id = :trialId 
        LIMIT 1
     ];

     List<Trial_Usage__c> existing = [
        SELECT Id
        FROM Trial_Usage__c
        WHERE Trial__c = :trialId
        AND Record_Date__c = :recordDate
        LIMIT 1
    ];

      if (!existing.isEmpty()) {
        throw new AuraHandledException(
            'A Trial Usage with date ' + String.valueOf(recordDate) +
            ' is already existing on Trial "' + trial.Name + '".'
        );
    }


        try {
            Trial_Usage__c tu = new Trial_Usage__c(
                Trial__c = trialId,
                Record_Date__c = recordDate
            );
            insert tu;

            if (trial.Status_of_Demo_Trial__c == 'Proposal') {
            trial.Status_of_Demo_Trial__c = 'Ongoing';
            update trial;
        }

            return tu.Id;
        } catch (Exception e) {
            throw new AuraHandledException('Failed to create Trial Usage record: ' + e.getMessage());
        }
    }
 
    public class TrialPlotDataWrapper {
        @AuraEnabled public List<Plot_Treatment__c> plots;
        @AuraEnabled public List<Fertilizer__c> fertilizers;
        @AuraEnabled public List<Parameter__c> parameters;
        @AuraEnabled public List<Plot_Fertilizer_Application__c> fertilizerApplications;
        @AuraEnabled public List<Plot_Parameter_Application__c> parameterApplications;
        @AuraEnabled public Date recordDate;
 
        public TrialPlotDataWrapper(
            List<Plot_Treatment__c> plots,
            List<Fertilizer__c> fertilizers,
            List<Parameter__c> parameters,
            List<Plot_Fertilizer_Application__c> fertApps,
            List<Plot_Parameter_Application__c> paramApps,
            Date recordDate
        ) {
            this.plots = plots;
            this.fertilizers = fertilizers;
            this.parameters = parameters;
            this.fertilizerApplications = fertApps;
            this.parameterApplications = paramApps;
            this.recordDate = recordDate;
        }
    }
}