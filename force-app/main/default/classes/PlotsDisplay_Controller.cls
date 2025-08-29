public without sharing class PlotsDisplay_Controller {

    @AuraEnabled(cacheable=true)
    public static List<PlotTreatmentWrapper> getAllPlotTreatments(Id trialUsageId) {
        List<PlotTreatmentWrapper> result = new List<PlotTreatmentWrapper>();
        Set<Id> plotIds = new Set<Id>();
        Map<Id, PlotTreatmentWrapper> treatmentMap = new Map<Id, PlotTreatmentWrapper>();

        try {
            // 1. Get Plot IDs from Fertilizer Applications
            List<Plot_Fertilizer_Application__c> fertilizerApplications = [
                SELECT Id, Name, Application_Rate__c,Plot_Treatment__r.Name,
                       Fertilizer__r.Name, Fertilizer__r.Type__c,
                       Plot_Treatment__r.Id,Application_UOM__c,MRP_Quantity__c,
                       Plot_Treatment__c,MRP_UOM__c
                FROM Plot_Fertilizer_Application__c
                WHERE Trial_Usage__c = :trialUsageId
                AND Plot_Treatment__c != null
            ];

            for (Plot_Fertilizer_Application__c fa : fertilizerApplications) {
                plotIds.add(fa.Plot_Treatment__c);
            }

            // 2. Get Plot IDs from Parameter Applications
            List<Plot_Parameter_Application__c> parameterApplications = [
                SELECT Id, Name, Application_Rate__c,Plot_Treatment__r.Name,
                       Parameter__r.Name,
                       Plot_Treatment__r.Id,
                       Plot_Treatment__c
                FROM Plot_Parameter_Application__c
                WHERE Trial_Usage__c = :trialUsageId
                AND Plot_Treatment__c != null
            ];

            for (Plot_Parameter_Application__c pa : parameterApplications) {
                plotIds.add(pa.Plot_Treatment__c);
            }


            if (plotIds.isEmpty()) return result;

            List<Plot_Treatment__c> plots = [
                SELECT Id, Name
                FROM Plot_Treatment__c
                WHERE Id IN :plotIds
            ];

            for (Plot_Treatment__c plot : plots) {
                treatmentMap.put(plot.Id, new PlotTreatmentWrapper(plot.Id, plot.Name));
            }

            
            for (Plot_Fertilizer_Application__c fa : fertilizerApplications) {
                if (treatmentMap.containsKey(fa.Plot_Treatment__c)) {
                    treatmentMap.get(fa.Plot_Treatment__c).fertilizerApplications.add(
                        new FertilizerApplicationWrapper(
                            fa.Id,
                            fa.Application_Rate__c,
                            fa.Fertilizer__r != null ? fa.Fertilizer__r.Name : '',
                            fa.Fertilizer__r != null ? fa.Fertilizer__r.Type__c : '',
                            fa.Plot_Treatment__r.Name,
                            fa.Application_UOM__c,
                            fa.MRP_Quantity__c,
                            fa.MRP_UOM__c
                        )
                    );
                }
            }

            // 6. Add parameter applications
            for (Plot_Parameter_Application__c pa : parameterApplications) {
                if (treatmentMap.containsKey(pa.Plot_Treatment__c)) {
                    treatmentMap.get(pa.Plot_Treatment__c).parameterApplications.add(
                        new ParameterApplicationWrapper(
                            pa.Id,
                            pa.Application_Rate__c,
                            pa.Parameter__r != null ? pa.Parameter__r.Name : '',
                            pa.Plot_Treatment__r.Name
                        )
                    );
                }
            }

            result = treatmentMap.values();
        } catch (Exception ex) {
            System.debug('Error: ' + ex.getMessage());
        }

        return result;
    }

    public class PlotTreatmentWrapper {
        @AuraEnabled public Id treatmentId;
        @AuraEnabled public String treatmentName;
        @AuraEnabled public List<FertilizerApplicationWrapper> fertilizerApplications = new List<FertilizerApplicationWrapper>();
        @AuraEnabled public List<ParameterApplicationWrapper> parameterApplications = new List<ParameterApplicationWrapper>();

        public PlotTreatmentWrapper(Id id, String name) {
            this.treatmentId = id;
            this.treatmentName = name;
        }
    }

    public class FertilizerApplicationWrapper {
        @AuraEnabled public Id Id;
        @AuraEnabled public Decimal applicationRate;
        @AuraEnabled public String fertilizerName;
        @AuraEnabled public String fertilizerType;
        @AuraEnabled public String plotName;
        @AuraEnabled public String applicationUom;
        @AuraEnabled public Decimal mrpQty;
         @AuraEnabled public String mrpUom;
       

        public FertilizerApplicationWrapper(Id Id, Decimal rate, String name, String type, String plotName,String applicationUom,Decimal mrpQty,String mrpUom) {
            this.Id = Id;
            this.applicationRate = rate;
            this.fertilizerName = name;
            this.fertilizerType = type;
            this.plotName = plotName;
            this.applicationUom = applicationUom;
            this.mrpQty = mrpQty;
            this.mrpUom = mrpUom; 
        }
    }

    public class ParameterApplicationWrapper {
        @AuraEnabled public Id Id;
        @AuraEnabled public Decimal applicationRate;
        @AuraEnabled public String parameterName;
        @AuraEnabled public String plotName;

        public ParameterApplicationWrapper(Id Id, Decimal rate, String name, String plotName) {
            this.Id = Id;
            this.applicationRate = rate;
            this.parameterName = name;
            this.plotName = plotName;
        }
    }
}