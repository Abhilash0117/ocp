public with sharing class TotalDistanceAPICallOut {
    
    @future(callout=true)
    public static void calculateAndUpdateTotalDistance(Id visitId) {
        try {
            Visit__c currentVisit = [
                SELECT Id, 
                       Day_Visit_Plan__c,
                       Punch_Out_GeoLocation__Latitude__s,
                       Punch_Out_GeoLocation__Longitude__s,
                       CreatedDate
                FROM Visit__c
                WHERE Id = :visitId
                AND Punch_Out_GeoLocation__Latitude__s != NULL
                AND Punch_Out_GeoLocation__Longitude__s != NULL
            ];
            
            Day_Visit_Plan__c dvp = [
                SELECT Id, 
                       Total_Distance_Covered__c,
                       Check_In_GeoLocation__Latitude__s,
                       Check_In_GeoLocation__Longitude__s,
                       User__c,
                       CreatedDate
                FROM Day_Visit_Plan__c
                WHERE Id = :currentVisit.Day_Visit_Plan__c
                AND DAY_ONLY(CreatedDate) = TODAY  
                FOR UPDATE
            ];
            
            
            Decimal startLat, startLong;
            
            
            DateTime todayStart = DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0));
            DateTime todayEnd = DateTime.newInstance(Date.today(), Time.newInstance(23, 59, 59, 999));
            
            List<Visit__c> previousVisitsToday = [
                SELECT Punch_Out_GeoLocation__Latitude__s,
                       Punch_Out_GeoLocation__Longitude__s
                FROM Visit__c
                WHERE Day_Visit_Plan__c = :currentVisit.Day_Visit_Plan__c
                AND Id != :visitId
                AND Punch_Out_GeoLocation__Latitude__s != NULL
                AND Punch_Out_GeoLocation__Longitude__s != NULL
                AND CreatedDate >= :todayStart
                AND CreatedDate <= :todayEnd
                ORDER BY Punch_Out_Date_Time__c DESC
                LIMIT 1
            ];
            
            if (!previousVisitsToday.isEmpty()) {
                startLat = previousVisitsToday[0].Punch_Out_GeoLocation__Latitude__s;
                startLong = previousVisitsToday[0].Punch_Out_GeoLocation__Longitude__s;
                System.debug('Using previous visit punch-out location as start point');
            } else {
                startLat = dvp.Check_In_GeoLocation__Latitude__s;
                startLong = dvp.Check_In_GeoLocation__Longitude__s;
                System.debug('Using check-in location as start point (first visit today)');
            }
            
            Decimal segmentDistance = calculateSegmentDistance(
                startLat,
            startLong,
            currentVisit.Punch_Out_GeoLocation__Latitude__s,
            currentVisit.Punch_Out_GeoLocation__Longitude__s
                );
            
            Decimal currentTotalDistance = dvp.Total_Distance_Covered__c != null ?
                dvp.Total_Distance_Covered__c : 0;
            
            dvp.Total_Distance_Covered__c = currentTotalDistance + segmentDistance;
            
            update dvp;
            
            System.debug('Distance updated for User: ' + dvp.User__c);
            System.debug('Date: ' + Date.today());
            System.debug('Segment distance: ' + segmentDistance + ' km');
            System.debug('New total distance: ' + dvp.Total_Distance_Covered__c + ' km');
            
        } catch (Exception e) {
            System.debug('Error in calculateAndUpdateTotalDistance: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
        }
    }
    
    private static Decimal calculateSegmentDistance(Decimal startLat, Decimal startLong,
    Decimal endLat, Decimal endLong) {
        try {
            if (startLat == null || startLong == null || endLat == null || endLong == null) {
                System.debug('Invalid coordinates - returning 0');
                return 0;
            }
            
            String accessToken = 'pk.eyJ1IjoieWFzaHZ2YW50aCIsImEiOiJjbWY2YzVuajMwZmg4Mmxwd3UxNmpwb212In0.0PFkIcm5CATQNCrQ2JjpvQ';
            
            if (String.isBlank(accessToken)) {
                System.debug('MapBox API token not configured');
                return 0;
            }
            
            
            String endpoint = 'https://api.mapbox.com/directions/v5/mapbox/driving/' +
                startLong + ',' + startLat + ';' +
                endLong + ',' + endLat +
                '?access_token=' + accessToken +
                '&geometries=geojson' +
                '&alternatives=true';
            
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod('GET');
            request.setTimeout(60000);
            
            HttpResponse response = http.send(request);
            
            if (response.getStatusCode() == 200) {
                Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                List<Object> routes = (List<Object>) result.get('routes');
                
                if (routes != null && !routes.isEmpty()) {
                    Decimal shortestDistance = null;
                    
                    
                    for (Object routeObj : routes) {
                        Map<String, Object> route = (Map<String, Object>) routeObj;
                        Object distanceObj = route.get('distance');
                        
                        if (distanceObj != null) {
                            Decimal distanceInMeters = Decimal.valueOf(String.valueOf(distanceObj));
                            
                            
                            System.debug('Route distance: ' + distanceInMeters + ' meters');
                            
                            
                            if (shortestDistance == null || distanceInMeters < shortestDistance) {
                                shortestDistance = distanceInMeters;
                            }
                        }
                    }
                    
                    if (shortestDistance != null) {
                        Decimal distanceInKm = (shortestDistance / 1000).setScale(2);
                        System.debug('Selected shortest distance: ' + shortestDistance +
                            ' meters (' + distanceInKm + ' km)');
                        return distanceInKm;
                    }
                }
                
                System.debug('No routes found in response');
                return 0;
                
            } else {
                System.debug('MapBox API Error - Status: ' + response.getStatusCode() +
                    ', Body: ' + response.getBody());
                return 0;
            }
            
        } catch (Exception e) {
            System.debug('Error in calculateSegmentDistance: ' + e.getMessage());
            return 0;
        }
    }
}