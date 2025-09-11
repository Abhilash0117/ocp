public with sharing class FarmerLocationService {
    
    @AuraEnabled
    public static List<Farmer__c> getPendingFarmersForCurrentUser() {
        return [
            SELECT Id, Name, CreatedDate
            FROM Farmer__c 
            WHERE Location_Status__c = 'Pending' 
            AND Location_Updated_By__c = :UserInfo.getUserId()
            AND Location_Capture_Attempted__c = false
            ORDER BY CreatedDate DESC
            LIMIT 50
        ];
    }
    
    public static void publishLocationCaptureEvents(List<Farmer__c> farmers){
        System.debug('PUBLISHING LOCATION CAPTURE EVENTS!');
        
        List<Farmer_Location_Capture_Event__e> events = new List<Farmer_Location_Capture_Event__e>();
        
        for (Farmer__c farmer : farmers) {
            Farmer_Location_Capture_Event__e event = new Farmer_Location_Capture_Event__e();
            event.Farmer_Id__c = farmer.Id;
            event.User_Id__c = farmer.Location_Updated_By__c;
            //event.Visit_Id__c = farmerToVisitMap.get(farmer.Id);
            events.add(event);
        }
        
        if (!events.isEmpty()) {
            EventBus.publish(events);
        }
    }
    
    
    /* @AuraEnabled
    public static void updateFarmerLocation(String farmerId, Decimal latitude, Decimal longitude) {
        System.debug(' UPDATING FARMER LOCATION!');
        
        try {
            Farmer__c farmer = [SELECT Id FROM Farmer__c WHERE Id = :farmerId LIMIT 1];
            
            farmer.Geo_Location__Latitude__s = latitude;
            farmer.Geo_Location__Longitude__s = longitude;
            farmer.Location_Status__c = 'Updated';
            farmer.Location_Capture_Attempted__c = true;
            
            update farmer;
            
            System.debug('Farmer geolocation saved, now calling API class...');
            
            AddressUpdateWith_LatLong.updateAddressFromGeoLocation(farmer.Id,'Farmer');
            
            System.debug('FARMER LOCATION UPDATED SUCCESSFULLY!');
            
        } catch (Exception e) {
            throw new AuraHandledException('Error updating farmer location: ' + e.getMessage());
        }
    }*/
    
    @AuraEnabled
    public static void updateFarmerLocation(String farmerId, Decimal latitude, Decimal longitude) {
        System.debug('UPDATING FARMER LOCATION!');
        
        try {
            
            Farmer__c farmer = [
            SELECT Id, Geo_Location__Latitude__s, Geo_Location__Longitude__s,
                   City__c, Address__PostalCode__s, Address__StateCode__s, 
                   Address__City__s, Address__Street__s, District__c, Location_Status__c
            FROM Farmer__c 
            WHERE Id = :farmerId LIMIT 1
              
        ];
            
            if(farmer.Location_Status__c == 'Updated') {
                System.debug('Location already updated for this farmer');
                return;
            }
            
            // Set the geolocation first (not yet update)
            farmer.Geo_Location__Latitude__s = latitude;
            farmer.Geo_Location__Longitude__s = longitude;
            farmer.Location_Status__c = 'Pending';
            farmer.Location_Capture_Attempted__c = true;
            
            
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
                
                farmer.City__c = cityValue;
                farmer.Address__City__s = cityValue;
                farmer.Address__PostalCode__s = geo.address.postcode;
                
                if (streetValue != null) {
                    farmer.Address__Street__s = streetValue;
                }
                if (geo.address.state != null && AddressUpdateWith_LatLong.stateNameToCode.containsKey(geo.address.state)) {
                    farmer.Address__StateCode__s = AddressUpdateWith_LatLong.stateNameToCode.get(geo.address.state);
                }
                if (geo.address.state_district != null) {
                    farmer.District__c = geo.address.state_district;
                }
                
                farmer.Location_Status__c = 'Updated';
            } else {
                farmer.Location_Status__c = 'Failed';
            }
            
            // ---- Only now do the DML ----
            update farmer;
            System.debug('FARMER LOCATION UPDATED SUCCESSFULLY!');
            
        } catch (Exception e) {
            throw new AuraHandledException('Error updating farmer location: ' + e.getMessage());
        }
    }
    
    
    // @AuraEnabled
    // public static void updateVisitLocation(String visitId, Decimal latitude, Decimal longitude) {
        //     System.debug('UPDATING VISIT LOCATION!');
        
        //     try {
            //         Visit__c visit = [SELECT Id,Farmer__c FROM Visit__c WHERE Id = :visitId LIMIT 1];
            //         //Farmer__c farmer = [SELECT Id FROM Farmer__c];
            
            //         visit.Punch_In_GeoLocation__Latitude__s = latitude;
            //         visit.Punch_In_GeoLocation__Longitude__s = longitude;
            
            //         update visit;
            
            
            //         System.debug('VISIT LOCATION UPDATED SUCCESSFULLY!');
            
        //     } catch (Exception e) {
            //         throw new AuraHandledException('Error updating visit location: ' + e.getMessage());
        //     }
    // }
    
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
    
    
    @AuraEnabled
    public static void handleLocationCaptureFailure(String farmerId, String errorMessage) {
        try {
            Farmer__c farmer = [SELECT Id FROM Farmer__c WHERE Id = :farmerId LIMIT 1];
            farmer.Location_Status__c = 'Failed';
            farmer.Location_Capture_Attempted__c = true;
            update farmer;
        } catch (Exception e) {
            System.debug(' Error handling location capture failure: ' + e.getMessage());
        }
    }
}