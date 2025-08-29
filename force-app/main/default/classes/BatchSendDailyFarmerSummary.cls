global class BatchSendDailyFarmerSummary implements Database.Batchable<SObject>, Database.Stateful {

    Map<Id, Map<Id, List<Farmer__c>>> headToAgronomistFarmers = new Map<Id, Map<Id, List<Farmer__c>>>();
    Map<Id, User> userMap = new Map<Id, User>(); // agronomist users
    Map<Id, User> headUsers = new Map<Id, User>(); // head users

    global Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug('START: Fetching today\'s Farmer__c records');
        return Database.getQueryLocator([
            SELECT Id, Name, CreatedDate, OwnerId, Mobile_Number__c, Email__c, 
                   No_Of_Farmland__c, Address__City__s
            FROM Farmer__c
            WHERE CreatedDate = TODAY
        ]);
    }

    global void execute(Database.BatchableContext bc, List<SObject> scope) {
        System.debug('EXECUTE: Processing scope of size ' + scope.size());

        Set<Id> ownerIds = new Set<Id>();
        for (Farmer__c farmer : (List<Farmer__c>) scope) {
            ownerIds.add(farmer.OwnerId);
        }

        Map<Id, User> agronomists = new Map<Id, User>([
            SELECT Id, Name, Email, ManagerId, UserRole.Name, Profile.Name
            FROM User
            WHERE Id IN :ownerIds
        ]);

        System.debug('Fetched ' + agronomists.size() + ' Agronomist Users');

        Set<Id> headIds = new Set<Id>();
        for (User ag : agronomists.values()) {
            if (ag.UserRole != null && ag.UserRole.Name == 'Agronomist' &&
                ag.Profile != null && ag.Profile.Name == 'Agronomist' &&
                ag.ManagerId != null) {
                headIds.add(ag.ManagerId);
            }
        }

        System.debug('Detected ' + headIds.size() + ' unique Agronomist Heads');

        for (User head : [
            SELECT Id, Name, Email
            FROM User
            WHERE Id IN :headIds
            AND Profile.Name = 'Agronomist Head'
        ]) {
            headUsers.put(head.Id, head);
        }

        System.debug('Final Head User count = ' + headUsers.size());

        for (Farmer__c farmer : (List<Farmer__c>) scope) {
            User ag = agronomists.get(farmer.OwnerId);
            if (ag != null && ag.ManagerId != null && headUsers.containsKey(ag.ManagerId)) {
                Id headId = ag.ManagerId;
                Id agId = ag.Id;

                if (!headToAgronomistFarmers.containsKey(headId)) {
                    headToAgronomistFarmers.put(headId, new Map<Id, List<Farmer__c>>());
                }
                Map<Id, List<Farmer__c>> agMap = headToAgronomistFarmers.get(headId);

                if (!agMap.containsKey(agId)) {
                    agMap.put(agId, new List<Farmer__c>());
                    userMap.put(agId, ag);
                }

                agMap.get(agId).add(farmer);
            }
        }

        System.debug('Grouped data: ' + JSON.serialize(headToAgronomistFarmers));
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('FINISH: Preparing notifications & emails');

        for (Id headId : headToAgronomistFarmers.keySet()) {
            User head = headUsers.get(headId);
            Map<Id, List<Farmer__c>> agMap = headToAgronomistFarmers.get(headId);

            Integer totalFarmers = 0;
            String emailBody = '<p>Hello ' + head.Name + ',</p>';
            emailBody += '<p>Here is the summary of Farmers created today by your Agronomists:</p>';

            for (Id agId : agMap.keySet()) {
                User agronomist = userMap.get(agId);
                List<Farmer__c> farmers = agMap.get(agId);
                totalFarmers += farmers.size();

                emailBody += '<h3>Agronomist: ' + agronomist.Name + '</h3>';
                emailBody += '<table border="1" style="border-collapse: collapse;">';
                emailBody += '<tr>' +
                             '<th>Name</th>' +
                             '<th>Mobile</th>' +
                             '<th>Email</th>' +
                             '<th>Number of Farmlands</th>' +
                             '<th>City</th>' +
                             '<th>Created Date</th>' +
                             '</tr>';

                for (Farmer__c farmer : farmers) {
                    emailBody += '<tr>' +
                                 '<td>' + farmer.Name + '</td>' +
                                 '<td>' + farmer.Mobile_Number__c + '</td>' +
                                 '<td>' + farmer.Email__c + '</td>' +
                                 '<td>' + String.valueOf(farmer.No_Of_Farmland__c) + '</td>' +
                                 '<td>' + farmer.Address__City__s + '</td>' +
                                 '<td>' + String.valueOf(farmer.CreatedDate) + '</td>' +
                                 '</tr>';
                }

                emailBody += '</table><br>';
            }

            emailBody += '<p>Total Farmers Created Today: <strong>' + totalFarmers + '</strong></p>';
            emailBody += '<p>Regards,<br/></p>';

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { 'anjali.singh@utilitarianlabs.com' });
            mail.setSubject('Daily Farmer Creation Summary');
            mail.setHtmlBody(emailBody);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });

            System.debug('Sent email to Agronomist Head: ' + head.Name + ' | Total Farmers: ' + totalFarmers);

            
            sendCustomNotification(new Set<String>{ head.Id }, head.Id , totalFarmers);

        }
    }

    private void sendCustomNotification(Set<String> recipientIds, Id targetId, Integer count) {
        try {
            CustomNotificationType notificationType = [
                SELECT Id FROM CustomNotificationType 
                WHERE DeveloperName = 'Farmers_Created_Today' 
                LIMIT 1
            ];

            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setNotificationTypeId(notificationType.Id);
            notification.setTitle('Farmers Onboarded');
            notification.setBody('Hi,\n\n' + count + ' farmers were onboarded today under your Agronomists.');
            if (targetId != null) {
                notification.setTargetId(targetId);
            }

            notification.send(recipientIds);
            System.debug('Custom notification sent to: ' + recipientIds);

        } catch (Exception e) {
            System.debug('Custom Notification failed: ' + e.getMessage());
        }
    }
}