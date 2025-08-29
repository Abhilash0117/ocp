global class BatchSendDailySummary implements Database.Batchable<SObject>, Database.Stateful {

    // FARMER summary maps
    Map<Id, Map<Id, List<Farmer__c>>> headToAgronomistFarmers = new Map<Id, Map<Id, List<Farmer__c>>>();

    // RETAILER summary maps
    Map<Id, Map<Id, List<Account>>> headToAgRetailers = new Map<Id, Map<Id, List<Account>>>();

    Map<Id, User> userMap = new Map<Id, User>(); // Agronomist users
    Map<Id, User> headUsers = new Map<Id, User>(); // Agronomist Head users

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id FROM User WHERE Profile.Name = 'Agronomist' AND IsActive = TRUE
        ]); // Dummy query to kick off batch
    }

    global void execute(Database.BatchableContext bc, List<SObject> scope) {
        Date today = Date.today();

        // Collect today's farmers and retailers
        List<Farmer__c> farmersToday = [
            SELECT Id, Name, CreatedDate, OwnerId, Mobile_Number__c, Email__c,
                   No_Of_Farmland__c, Address__City__s
            FROM Farmer__c
            WHERE CreatedDate = TODAY
        ];

        system.debug('farmersToday >> ' + farmersToday);
        List<Account> retailersToday = [
            SELECT Id, Name, CreatedDate, OwnerId, Phone, BillingCity
            FROM Account
            WHERE CreatedDate = TODAY
        ];
        system.debug('retailersToday >> ' + retailersToday);

        Set<Id> ownerIds = new Set<Id>();
        for (Farmer__c f : farmersToday) ownerIds.add(f.OwnerId);
        for (Account a : retailersToday) ownerIds.add(a.OwnerId);

        Map<Id, User> agronomists = new Map<Id, User>([
            SELECT Id, Name, Email, ManagerId, UserRole.Name, Profile.Name
            FROM User
            WHERE Id IN :ownerIds
        ]);

        Set<Id> headIds = new Set<Id>();
        for (User ag : agronomists.values()) {
            if (ag.UserRole != null && ag.UserRole.Name == 'Agronomist' &&
                ag.Profile != null && ag.Profile.Name == 'Agronomist' &&
                ag.ManagerId != null) {
                headIds.add(ag.ManagerId);
            }
        }

        for (User head : [
            SELECT Id, Name, Email
            FROM User
            WHERE Profile.Name = 'Agronomist Head' AND IsActive = True
        ]) {
            headUsers.put(head.Id, head);
        }

        // Process Farmers
        for (Farmer__c farmer : farmersToday) {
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

        // Process Retailers
        for (Account acc : retailersToday) {
            User ag = agronomists.get(acc.OwnerId);
            if (ag != null && ag.ManagerId != null && headUsers.containsKey(ag.ManagerId)) {
                Id headId = ag.ManagerId;
                Id agId = ag.Id;

                if (!headToAgRetailers.containsKey(headId)) {
                    headToAgRetailers.put(headId, new Map<Id, List<Account>>());
                }
                Map<Id, List<Account>> agMap = headToAgRetailers.get(headId);

                if (!agMap.containsKey(agId)) {
                    agMap.put(agId, new List<Account>());
                    userMap.put(agId, ag);
                }

                agMap.get(agId).add(acc);
            }
        }
    }

    global void finish(Database.BatchableContext bc) {
        Set<Id> allHeadIds = new Set<Id>();
        allHeadIds.addAll(headToAgronomistFarmers.keySet());
        allHeadIds.addAll(headToAgRetailers.keySet());
        
        system.debug('headToAgronomistFarmers >> ' + headToAgronomistFarmers);
        system.debug('headToAgRetailers >> ' + headToAgRetailers);
        system.debug('allHeadIds >> ' + allHeadIds);

        for (Id headId : allHeadIds) {
            User head = headUsers.get(headId);
            String emailBody = '<p>Hello ' + head.Name + ',</p>';
            emailBody += '<p>Here is the summary of Farmers and Retailers created today by your Agronomists:</p>';

            Integer totalFarmers = 0;
            Integer totalRetailers = 0;

            if (headToAgronomistFarmers.containsKey(headId)) {
                Map<Id, List<Farmer__c>> agMap = headToAgronomistFarmers.get(headId);
                for (Id agId : agMap.keySet()) {
                    User ag = userMap.get(agId);
                    List<Farmer__c> farmers = agMap.get(agId);
                    totalFarmers += farmers.size();

                    emailBody += '<h3>Farmers Created by Agronomist: ' + ag.Name + '</h3>';
                    emailBody += '<table border="1" style="border-collapse: collapse;">';
                    emailBody += '<tr><th>Name</th><th>Mobile</th><th>Email</th><th>No. of Farmlands</th><th>City</th><th>Created Date</th></tr>';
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
                     emailBody += '<p><strong>Total Farmers: ' + totalFarmers + '</strong></p>';
                }
            }

            if (headToAgRetailers.containsKey(headId)) {
                Map<Id, List<Account>> agMap = headToAgRetailers.get(headId);
                for (Id agId : agMap.keySet()) {
                    User ag = userMap.get(agId);
                    List<Account> accs = agMap.get(agId);
                    totalRetailers += accs.size();

                    emailBody += '<h3>Retailers Created by Agronomist: ' + ag.Name + '</h3>';
                    emailBody += '<table border="1" style="border-collapse: collapse;">';
                    emailBody += '<tr><th>Name</th><th>Phone</th><th>Billing City</th><th>Created Date</th></tr>';
                    for (Account acc : accs) {
                        emailBody += '<tr>' +
                                     '<td>' + acc.Name + '</td>' +
                                     '<td>' + acc.Phone + '</td>' +
                                     '<td>' + acc.BillingCity + '</td>' +
                                     '<td>' + String.valueOf(acc.CreatedDate) + '</td>' +
                                     '</tr>';
                    }
                    emailBody += '</table><br>';
                }
            }

            //emailBody += '<p><strong>Total Farmers: ' + totalFarmers + '</strong></p>';
            emailBody += '<p><strong>Total Retailers: ' + totalRetailers + '</strong></p>';
            emailBody += '<p>Regards,<br/></p>';

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { head.Email, 'anjali.singh@utilitarianlabs.com' });
            mail.setSubject('Daily Farmer & Retailer Creation Summary');
            mail.setHtmlBody(emailBody);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            system.debug('Email Sent Successfully >> ');

            sendCustomNotification(new Set<String>{ head.Id }, head.Id, totalFarmers + totalRetailers);
        }
    }

    private void sendCustomNotification(Set<String> recipientIds, Id targetId, Integer count) {
        try {
            CustomNotificationType notificationType = [
                SELECT Id FROM CustomNotificationType 
                WHERE DeveloperName = 'Combined_Daily_Summary_Notification'
                LIMIT 1
            ];

            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setNotificationTypeId(notificationType.Id);
            notification.setTitle('Daily Summary');
            notification.setBody('Hi,\n\nToday, ' + count + ' total Farmers and Retailers were created under your Agronomists.');
            notification.setTargetId(targetId);
            notification.send(recipientIds);
            system.debug('Custom Notification Sent Successfully >> ');
        } catch (Exception e) {
            System.debug('Custom Notification failed: ' + e.getMessage());
        }
    }
}