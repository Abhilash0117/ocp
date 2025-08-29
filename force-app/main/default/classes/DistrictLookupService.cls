public with sharing class DistrictLookupService {
    
    public class DistrictResult {
        @AuraEnabled public String District {get; set;}
        @AuraEnabled public String state {get; set;}
        @AuraEnabled public String postalCode {get; set;}
    }
    
    public class PostOfficeResponse {
        public String Message;
        public String Status;
        public List<PostOffice> PostOffice;
    }
    public class PostOffice {
        public String Name;
        public String District;
        public String State;
        public String Pincode;
    }
    
    /**
* Method to fetch City, State and PostalCode based on District
*/
    @AuraEnabled(cacheable=true)
    public static List<DistrictResult> getDetailsByDistrict(String districtName) {
        System.debug('districtName-->' + districtName);
        List<DistrictResult> results = new List<DistrictResult>();
        try {
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint('https://api.postalpincode.in/postoffice/' + EncodingUtil.urlEncode(districtName, 'UTF-8'));
            req.setMethod('GET');
            req.setTimeout(60000);
            
            HttpResponse res = http.send(req);
            
            if(res.getStatusCode() == 200) {
                List<PostOfficeResponse> parsed = (List<PostOfficeResponse>) JSON.deserialize(res.getBody(), List<PostOfficeResponse>.class);
                if(parsed != null && !parsed.isEmpty() && parsed[0].Status == 'Success' && parsed[0].PostOffice != null) {
                    for(PostOffice po : parsed[0].PostOffice) {
                        DistrictResult dr = new DistrictResult();
                        dr.District = po.Name;
                        dr.state = po.State;
                        dr.postalCode = po.Pincode;
                        results.add(dr);
                        System.debug('Added Result => City: ' + dr.District + ', State: ' + dr.state + ', Pincode: ' + dr.postalCode);
                    }
                }
            }
        } catch(Exception e) {
            System.debug('Error while fetching district info: ' + e.getMessage());
        }
        return results;
    }
    
    public class Request {
        @InvocableVariable(required=true label='Farmer Record Id')
        public Id farmerId;
        
        @InvocableVariable(required=true label='District Name')
        public String districtName;
    }
    
    @InvocableMethod(label='Update Farmer From District API'
                     description='Fetch City, State, PostalCode from API and update Farmer record')
    public static void updateFarmerAddress(List<Request> requests) {
        System.debug('requests-->' + requests);

        for (Request req : requests) {
            if (req.farmerId != null && String.isNotBlank(req.districtName)) {
                updateFarmerAddressAsync(req.farmerId, req.districtName);
            }
        }
    }

    @future(callout=true)
    public static void updateFarmerAddressAsync(Id farmerId, String districtName) {
        try {
            System.debug('updateFarmerAddressAsync for FarmerId: ' + farmerId + ', District: ' + districtName);
            
            List<DistrictResult> results = getDetailsByDistrict(districtName);
            if (!results.isEmpty()) {
                DistrictResult dr = results[0];
                
                Farmer__c farmer = new Farmer__c(
                    Id = farmerId,
                    //City__c = dr.city,
                    City__c = dr.District,
                    Address__StateCode__s  = dr.state,
                    Address__PostalCode__s  = dr.postalCode 
                );
                
                update farmer;
                System.debug('Farmer updated successfully: ' + farmer);
            }
        } catch (Exception e) {
            System.debug('Error in updateFarmerAddressAsync: ' + e.getMessage());
        }
    }
   /* @InvocableMethod(label='Update Farmer From District API'
                     description='Fetch City, State, PostalCode from API and update Farmer record')
    public static void updateFarmerAddress(List<Request> requests) {
        System.debug('requests-->' + requests);
        List<Farmer__c> farmersToUpdate = new List<Farmer__c>();
        
        for (Request req : requests) {
            if (req.farmerId != null && String.isNotBlank(req.districtName)) {
                 System.debug('req.districtName-->' + req.districtName);
                List<DistrictResult> results = getDetailsByDistrict(req.districtName);
                
                if (!results.isEmpty()) {
                    DistrictResult dr = results[0];
                    
                    Farmer__c farmer = new Farmer__c(
                        Id = req.farmerId,
                        City__c = dr.city,
                        Address__Street__s = dr.state,
                        Address__PostalCode__s  = dr.postalCode 
                    );
                    System.debug('farmersToUpdate-->' + farmersToUpdate);
                    farmersToUpdate.add(farmer);
                }
            }
        }
        
        if (!farmersToUpdate.isEmpty()) {
            update farmersToUpdate;
        }
    }*/
}