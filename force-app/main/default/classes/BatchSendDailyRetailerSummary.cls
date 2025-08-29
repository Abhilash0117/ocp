global class BatchSendDailyRetailerSummary implements Database.Batchable<SObject>, Database.Stateful {

    Map<Id, Map<Id, List<Account>>> headToAgRetailers = new Map<Id, Map<Id, List<Account>>>();
    Map<Id, User> userMap = new Map<Id, User>();
    Map<Id, User> headUsers = new Map<Id, User>();

    global Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug('️ START: Fetching today\'s Retailer Accounts...');
        return Database.getQueryLocator([
            SELECT Id, Name, CreatedDate, OwnerId, Phone, BillingCity
            FROM Account
            WHERE CreatedDate = TODAY
        ]);
    }

    global void execute(Database.BatchableContext bc, List<SObject> scope) {
        System.debug(' EXECUTE: Processing scope of size: ' + scope.size());

        Set<Id> ownerIds = new Set<Id>();
        for (Account acc : (List<Account>) scope) {
            ownerIds.add(acc.OwnerId);
        }

        Map<Id, User> agronomists = new Map<Id, User>([
            SELECT Id, Name, Email, ManagerId, UserRole.Name, Profile.Name
            FROM User
            WHERE Id IN :ownerIds
        ]);

        System.debug(' Fetched ' + agronomists.size() + ' Agronomist Users');

        Set<Id> headIds = new Set<Id>();
        for (User ag : agronomists.values()) {
            if (ag.UserRole != null && ag.UserRole.Name == 'Agronomist' &&
                ag.Profile != null && ag.Profile.Name == 'Agronomist' &&
                ag.ManagerId != null) {
                headIds.add(ag.ManagerId);
            }
        }

        System.debug(' Unique Agronomist Heads identified: ' + headIds.size());

        for (User head : [
            SELECT Id, Name, Email
            FROM User
            WHERE Id IN :headIds
            AND Profile.Name = 'Agronomist Head'
        ]) {
            headUsers.put(head.Id, head);
        }

        System.debug(' Total valid Agronomist Head users: ' + headUsers.size());

        for (Account acc : (List<Account>) scope) {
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

        System.debug('Grouped Retailer data: ' + JSON.serialize(headToAgRetailers));
    }

    global void finish(Database.BatchableContext bc) {
        System.debug(' FINISH: Sending notifications & emails...');

        for (Id headId : headToAgRetailers.keySet()) {
            User head = headUsers.get(headId);
            Map<Id, List<Account>> agMap = headToAgRetailers.get(headId);

            Integer totalRetailers = 0;
            String emailBody = '<p>Hello ' + head.Name + ',</p>';
            emailBody += '<p>Here is the summary of Retailers created today by your Agronomists:</p>';

            for (Id agId : agMap.keySet()) {
                User ag = userMap.get(agId);
                List<Account> accs = agMap.get(agId);
                totalRetailers += accs.size();

                emailBody += '<h3>Agronomist: ' + ag.Name + '</h3>';
                emailBody += '<table border="1" style="border-collapse: collapse;">';
                emailBody += '<tr>' +
                             '<th>Name</th>' +
                             '<th>Phone</th>' +
                             '<th>Billing City</th>' +
                             '<th>Created Date</th>' +
                             '</tr>';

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

            emailBody += '<p>Total Retailers Created Today: <strong>' + totalRetailers + '</strong></p>';
            emailBody += '<p>Thank You</p>';

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { head.Email });
            mail.setSubject('Daily Retailer Creation Summary');
            mail.setHtmlBody(emailBody);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });

            System.debug(' Sent email to Agronomist Head: ' + head.Name + ' | Retailers: ' + totalRetailers);

            sendCustomNotification(new Set<String>{ head.Id }, head.Id, totalRetailers);
        }
    }

    private void sendCustomNotification(Set<String> recipientIds, Id targetId, Integer count) {
        try {
            CustomNotificationType notificationType = [
                SELECT Id FROM CustomNotificationType 
                WHERE DeveloperName = 'Retailers_Onboarded_Today_Notification' 
                LIMIT 1
            ];

            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setNotificationTypeId(notificationType.Id);
            notification.setTitle('Retailers Onboarded');
            notification.setBody('Hi,\n\n' + count + ' retailers were created today under your Agronomists.');
            notification.setTargetId(targetId);
            notification.send(recipientIds);

            System.debug(' Notification sent to: ' + recipientIds);

        } catch (Exception e) {
            System.debug(' Custom Notification failed: ' + e.getMessage());
        }
    }
}