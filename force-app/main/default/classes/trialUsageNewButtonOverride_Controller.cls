public with sharing class trialUsageNewButtonOverride_Controller {
//@AuraEnabled
//public static String saveTrialUsage(Map<String, Object> fieldMap) {
   // if (fieldMap == null || fieldMap.isEmpty()) {
    //    throw new AuraHandledException('No field data received.');
    //}

   // Map<String, Schema.SObjectField> fieldDefs = Schema.SObjectType.Trial_Usage__c.fields.getMap();
   // Trial_Usage__c trialUsage = new Trial_Usage__c();

    /*for (String fieldName : fieldMap.keySet()) {
        if (fieldDefs.containsKey(fieldName)) {
            trialUsage.put(fieldName, fieldMap.get(fieldName));
        }
    }*/
    //for (String fieldName : fieldMap.keySet()) {
   // if (fieldName == 'Name') continue;  
   // if (fieldDefs.containsKey(fieldName) && fieldDefs.get(fieldName).getDescribe().isCreateable()) {
       // trialUsage.put(fieldName, fieldMap.get(fieldName));
    //}
//}

   // trialUsage.Id = null;

    //insert trialUsage;

    //return trialUsage.Id;
//}

    //@AuraEnabled(cacheable=true)
//public static Trial_Usage__c getExistingTrialUsageRecord(Id recordId) {
   // return [
      //  SELECT Name, Trial__c, Plot_1_Product_Used__c, Plot_2_Product_Used__c, Parameters__c, Moment_Of_Application__c,
          //  Plot_1_DAP_Application_Rate__c, Plot_1_DAP_UOM__c,
          //  Plot_1_Urea_Application_Rate__c, Plot_1_Urea_UOM__c,
           // Plot_1_NPK_Application_Rate__c, Plot_1_NPK_UOM__c,
           // Plot_1_SSP_Application_Rate__c, Plot_1_SSP_UOM__c,
           // Plot_1_TSP_Application_Rate__c, Plot_1_TSP_UOM__c,
           // Plot_2_DAP_Application_Rate__c, Plot_2_DAP_UOM__c,
           // Plot_2_Urea_Application_Rate__c, Plot_2_Urea_UOM__c,
           // Plot_2_NPK_Application_Rate__c, Plot_2_NPK_UOM__c,
           // Plot_2_SSP_Application_Rate__c, Plot_2_SSP_UOM__c,
           // Plot_2_TSP_Application_Rate__c, Plot_2_TSP_UOM__c,
           // PFP_Application_Rate__c, PFP_UOM__c,
//PMG_Application_Rate__c, PMG_UOM__c,
          //  Yield_Application_Rate__c, Yield_UOM__c,
         //   NRP_Application_Rate__c, NRP_UOM__c,
           // CQA_Application_Rate__c, CQA_UOM__c,
            //Ca_Mg_Ratio_Application_Rate__c, Ca_Mg_Ratio_UOM__c,
          //  Mg_K_Ratio_Application_Rate__c, Mg_K_Ratio_UOM__c,
          //  Ca_K_Ratio_Application_Rate__c, Ca_K_Ratio_UOM__c,
           // ROI_Application_Rate__c, ROI_UOM__c,
            //CER_Application_Rate__c, CER_UOM__c,
           // Plant_Height_Application_Rate__c, Plant_Height_UOM__c,
            //P_D_Incidence_Application_Rate__c, P_D_Incidence_UOM__c,
           // WUE_Application_Rate__c, WUE_UOM__c,
            //NUE_Application_Rate__c, NUE_UOM__c,
          //  SOM_Change_Application_Rate__c, SOM_Chage_UOM__c,
           // HI_Application_Rate__c, HI_UOM__c,
           // TtoM_Application_Rate__c, T_to_M_UOM__c,
            //SH_Indicators_Application_Rate__c, SH_Indicators_UOM__c,
          //  Economic_Feasibility_Application_Rate__c, Economic_Feasibility_UOM__c
        //FROM Trial_Usage__c
       // WHERE Id = :recordId
      //  LIMIT 1
   // ];
//}

}