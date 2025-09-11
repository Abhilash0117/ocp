public with sharing class AccountCreationTable_Controller {

    @AuraEnabled
    public static void createAccountRecords(List<Map<String, String>> accounts, Id visitId) {
        System.debug('visit id===========>' + visitId);

        
        Visit__c lastVisit = [
            SELECT Id, Name, Punch_Out_Date_Time__c, Parent_Visit__c
            FROM Visit__c
            WHERE CreatedById = :UserInfo.getUserId()
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];

        
        // if (lastVisit == null || lastVisit.Punch_Out_Date_Time__c == null || lastVisit.Parent_Visit__c == null) {
        //     throw new AuraHandledException(
        //         'Please complete Punch Out and ensure Parent Visit is set for your last visit "' +
        //         (lastVisit != null ? lastVisit.Name : 'N/A') + '" before creating a Retailer record.'
        //     );
        // }

        List<Day_Visit_Plan__c> plans = [
            SELECT Id
            FROM Day_Visit_Plan__c
            WHERE CreatedById = :UserInfo.getUserId()
            AND CreatedDate = TODAY
            LIMIT 1
        ];

        if (plans.isEmpty()) {
            throw new AuraHandledException('Please do today\'s Check-In before creating a Retailer record');
        }

        List<Account> accountList = new List<Account>();
        for (Map<String, String> row : accounts) {
            Account acc = new Account(
                Name = row.get('name'),
                Phone = row.get('phone'),
                District__c = row.get('district'),
                Farmer_s_Average_Landholding_area__c = row.get('landholding'),
                Market__c = row.get('market'),
                No_Of_Retailers_Connect__c = (row.get('retailers') != null)
                    ? String.valueOf(row.get('retailers'))
                    : null,
                Visit__c = visitId,
                BillingCountry = 'India',
                BillingCountryCode = 'IN',
                BillingStreet = row.get('billingStreet'),
                BillingPostalCode = row.get('postalCode'),
                BillingStateCode = row.get('state'),
                City__c = row.get('city')
            );

            System.debug(
                'Name=' + row.get('name') +
                ', Phone=' + row.get('phone') +
                ', District=' + row.get('district') +
                ', Landholding=' + row.get('landholding') +
                ', Retailers=' + row.get('retailers') +
                ', Street=' + row.get('billingStreet') +
                ', PostalCode=' + row.get('postalCode') +
                ', State=' + row.get('state') +
                ', City=' + row.get('city')
            );

            accountList.add(acc);
        }

        insert accountList;
    }
}