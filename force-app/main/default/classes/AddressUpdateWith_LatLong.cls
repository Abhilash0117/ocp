public with sharing class AddressUpdateWith_LatLong {

    public class GeoResponse {
        public Address address;
    }

    public class Address {
        public String street;
        public String road;
        public String city;
        public String town;
        public String county;
        public String state_district;
        public String state;
        public String postcode;
    }

    public static Map<String, String> stateNameToCode = new Map<String, String>{
        'Andhra Pradesh' => 'AP','Arunachal Pradesh' => 'AR','Assam' => 'AS','Bihar' => 'BR',
        'Chhattisgarh' => 'CG','Goa' => 'GA','Gujarat' => 'GJ','Haryana' => 'HR',
        'Himachal Pradesh' => 'HP','Jharkhand' => 'JH','Karnataka' => 'KA','Kerala' => 'KL',
        'Madhya Pradesh' => 'MP','Maharashtra' => 'MH','Manipur' => 'MN','Meghalaya' => 'ML',
        'Mizoram' => 'MZ','Nagaland' => 'NL','Odisha' => 'OR','Punjab' => 'PB',
        'Rajasthan' => 'RJ','Sikkim' => 'SK','Tamil Nadu' => 'TN','Telangana' => 'TG',
        'Tripura' => 'TR','Uttar Pradesh' => 'UP','Uttarakhand' => 'UT','West Bengal' => 'WB',
        'Andaman and Nicobar Islands' => 'AN','Chandigarh' => 'CH','Dadra and Nagar Haveli and Daman and Diu' => 'DN',
        'Delhi' => 'DL','Jammu and Kashmir' => 'JK','Ladakh' => 'LA','Lakshadweep' => 'LD',
        'Puducherry' => 'PY'
    };

    @AuraEnabled(cacheable=true)
    public static GeoResponse getAddressFromLatLong(Decimal latitude, Decimal longitude) {
        GeoResponse result;
        try {
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            String endpoint = 'https://geocode.maps.co/reverse?lat=' + latitude + 
                              '&lon=' + longitude + 
                              '&api_key=68b81159bea23054465685mwn5baa7f';
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            req.setTimeout(60000);
            HttpResponse res = http.send(req);
            if(res.getStatusCode() == 200) {
                result = (GeoResponse) JSON.deserialize(res.getBody(), GeoResponse.class);
                System.debug('Reverse geocode result: ' + res.getBody());
            }
        } catch(Exception e) {
            System.debug('Error in getAddressFromLatLong: ' + e.getMessage());
        }
        return result;
    }

   
    public static void updateAddressFromGeoLocation(Id recordId, String objectType) {
        if(recordId == null || objectType == null) return;

        try {
            sObject rec;
            Decimal lat, lon;

            if(objectType == 'Farmer') {
                rec = [SELECT Id,Geo_Location__c, Geo_Location__Latitude__s, Geo_Location__Longitude__s,
                               City__c, Address__PostalCode__s, Address__StateCode__s, Address__City__s, Address__Street__s, District__c
                        FROM Farmer__c 
                        WHERE Id = :recordId LIMIT 1];
                lat = (Decimal)rec.get('Geo_Location__Latitude__s');
                lon = (Decimal)rec.get('Geo_Location__Longitude__s');
            } else if(objectType == 'Account') {
                rec = [SELECT Id, Geo_Location__Latitude__s, Geo_Location__Longitude__s,
                               BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry,
                               City__c, District__c
                        FROM Account 
                        WHERE Id = :recordId LIMIT 1];
                lat = (Decimal)rec.get('Geo_Location__Latitude__s');
                lon = (Decimal)rec.get('Geo_Location__Longitude__s');
            } else {
                return;
            }

            if(lat != null && lon != null) {
                GeoResponse geo = getAddressFromLatLong(lat, lon);
                if(geo != null && geo.address != null) {
                    String cityValue = geo.address.city != null ? geo.address.city :
                                       geo.address.town != null ? geo.address.town :
                                       geo.address.county;

                    String streetValue = null;
                    if(geo.address.street != null && geo.address.street.trim() != '') {
                        streetValue = geo.address.street.trim();
                    } else if(geo.address.road != null && geo.address.road.trim() != '') {
                        streetValue = geo.address.road.trim();
                    }

                    if(objectType == 'Farmer') {
                        rec.put('City__c', cityValue);
                        rec.put('Address__City__s', cityValue);
                        rec.put('Address__PostalCode__s', geo.address.postcode);
                        if(streetValue != null) {
                            rec.put('Address__Street__s', streetValue);
                        }
                        if(geo.address.state != null && stateNameToCode.containsKey(geo.address.state)) {
                            rec.put('Address__StateCode__s', stateNameToCode.get(geo.address.state));
                        }
                        if(geo.address.state_district != null) {
                            rec.put('District__c', geo.address.state_district);
                        }
                    } else if(objectType == 'Account') {
                        rec.put('BillingCity', cityValue);
                        rec.put('BillingPostalCode', geo.address.postcode);
                        if(streetValue != null) {
                            rec.put('BillingStreet', streetValue);
                        }
                        if(geo.address.state != null) {
                            rec.put('BillingState', geo.address.state); 
                        }
                        rec.put('BillingCountry', 'India');
                        rec.put('City__c', cityValue);
                        if(geo.address.state_district != null) {
                            rec.put('District__c', geo.address.state_district);
                        }
                    }

                    update rec;
                    System.debug(objectType + ' updated successfully: ' + rec);
                }
            }

        } catch(Exception e) {
            System.debug('Error updating ' + objectType + ': ' + e.getMessage());
        }
    }

    public class Request {
        @InvocableVariable(required=true label='Record Id')
        public Id recordId;

        @InvocableVariable(required=true label='Record Type') 
        public String recordType; 
    }

    @InvocableMethod(label='Update Address From GeoLocation API'
                     description='Fetch City, State, PostalCode from GeoLocation and update Farmer or Account record')
    public static void updateAddresses(List<Request> requests) {
        for(Request req : requests) {
            if(req.recordId != null && req.recordType != null) {
                updateAddressFromGeoLocation(req.recordId, req.recordType);
            }
        }
    }
}