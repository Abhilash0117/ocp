public with sharing class RetailerLocationService {
    
    @AuraEnabled
    public static List<Account> getPendingRetailersForCurrentUser() {
        return [
            SELECT Id, Name, CreatedDate
            FROM Account 
            WHERE Location_Status__c = 'Pending' 
            AND Location_Updated_By__c = :UserInfo.getUserId()
            AND Location_Capture_Attempted__c = false
            ORDER BY CreatedDate DESC
            LIMIT 50
        ];
    }
    
    public static void publishLocationCaptureEvents(List<Account> retailers){
        System.debug('PUBLISHING RETAILER LOCATION CAPTURE EVENTS!');
        
        List<Farmer_Location_Capture_Event__e> events = new List<Farmer_Location_Capture_Event__e>();
        
        for (Account retailer : retailers) {
            Farmer_Location_Capture_Event__e event = new Farmer_Location_Capture_Event__e();
            event.Retailer_Id__c = retailer.Id;
            event.User_Id__c = retailer.Location_Updated_By__c;
            //event.Visit_Id__c = retailerToVisitMap.get(retailer.Id);
            events.add(event);
        }
        
        if (!events.isEmpty()) {
            EventBus.publish(events);
        }
    }
    
    // public static void publishVisitLocationCaptureEvents(List<Visit__c> visits) {
        //     List<Farmer_Location_Capture_Event__e> events = new List<Farmer_Location_Capture_Event__e>();
        
        //     for (Visit__c visit : visits) {
            
            //         Farmer_Location_Capture_Event__e event = new Farmer_Location_Capture_Event__e();
            //         event.Visit_Id__c = visit.Id;
            //         event.Farmer_Id__c = visit.Farmer__c;
            //         event.User_Id__c = UserInfo.getUserId();
            //         events.add(event);
            
        //     }
        
        //     if (!events.isEmpty()) {
            //         EventBus.publish(events);
        //     }
    // }
    
    /* @AuraEnabled
    public static void updateRetailerLocation(String retailerId, Decimal latitude, Decimal longitude) {
        System.debug('UPDATING RETAILER LOCATION!');
        
        try {
            Account retailer = [SELECT Id FROM Account WHERE Id = :retailerId LIMIT 1];
            
            retailer.Geo_Location__Latitude__s = latitude;
            retailer.Geo_Location__Longitude__s = longitude;
            retailer.Location_Status__c = 'Updated';
            retailer.Location_Capture_Attempted__c = true;
            
            update retailer;
            AddressUpdateWith_LatLong.updateAddressFromGeoLocation(retailer.Id,'Account');
            
            System.debug('RETAILER LOCATION UPDATED SUCCESSFULLY!');
            
        } catch (Exception e) {
            throw new AuraHandledException('Error updating retailer location: ' + e.getMessage());
        }
    }*/
    
    @AuraEnabled
    public static void updateRetailerLocation(String retailerId, Decimal latitude, Decimal longitude) {
        System.debug('UPDATING RETAILER LOCATION!');
        
        try {
            // Fetch retailer
            Account retailer = [
            SELECT Id, Geo_Location__Latitude__s, Geo_Location__Longitude__s,
                   BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry,
                   City__c, District__c, Location_Status__c
            FROM Account
            WHERE Id = :retailerId LIMIT 1
        ];
            
            if(retailer.Location_Status__c == 'Updated') {
                System.debug('Location already updated for this retailer');
                return;
            }
            
            retailer.Geo_Location__Latitude__s = latitude;
            retailer.Geo_Location__Longitude__s = longitude;
            retailer.Location_Capture_Attempted__c = true;
            retailer.Location_Status__c = 'Pending';
            
            // ---- Do callout BEFORE DML ----
            AddressUpdateWith_LatLong.GeoResponse geo =
                AddressUpdateWith_LatLong.getAddressFromLatLong(latitude, longitude);
            
            if (geo != null && geo.address != null) {
                String cityValue = geo.address.city != null ? geo.address.city :
                    geo.address.town != null ? geo.address.town :
                    geo.address.county;
                
                String streetValue;
                if (geo.address.street != null && geo.address.street.trim() != '') {
                    streetValue = geo.address.street.trim();
                } else if (geo.address.road != null && geo.address.road.trim() != '') {
                    streetValue = geo.address.road.trim();
                }
                
                retailer.BillingCity = cityValue;
                retailer.BillingPostalCode = geo.address.postcode;
                if (streetValue != null) {
                    retailer.BillingStreet = streetValue;
                }
                if (geo.address.state != null) {
                    retailer.BillingState = geo.address.state;
                }
                retailer.BillingCountry = 'India';
                retailer.City__c = cityValue;
                if (geo.address.state_district != null) {
                    retailer.District__c = geo.address.state_district;
                }
                
                retailer.Location_Status__c = 'Updated';
            } else {
                retailer.Location_Status__c = 'Failed';
            }
            
            
            update retailer;
            System.debug('RETAILER LOCATION UPDATED SUCCESSFULLY!');
            
        } catch (Exception e) {
            throw new AuraHandledException('Error updating retailer location: ' + e.getMessage());
        }
    }
    
    
    @AuraEnabled
    public static void handleLocationCaptureFailure(String retailerId, String errorMessage) {
        try {
            Account retailer = [SELECT Id FROM Account WHERE Id = :retailerId LIMIT 1];
            retailer.Location_Status__c = 'Failed';
            retailer.Location_Capture_Attempted__c = true;
            update retailer;
        } catch (Exception e) {
            System.debug('Error handling retailer location capture failure: ' + e.getMessage());
        }
    }
}