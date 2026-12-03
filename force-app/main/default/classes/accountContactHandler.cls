public with sharing class accountContactHandler {
    @AuraEnabled(cacheable=false)
    public static void saveAccountContact(String accountName, String website, String firstName, String lastName, String email, String phone, String base64FileContent) {
        try {
            Account acc = [SELECT Id FROM Account WHERE Name = :accountName LIMIT 1];
            if (acc == null) {
                System.debug('new Account createrd');

                acc = new Account(Name = accountName, Website = website);
                insert acc;
            }

            Contact existingContact = [SELECT Id FROM Contact WHERE FirstName = :firstName AND LastName = :lastName LIMIT 1];
            if (existingContact != null) {
                throw new AuraHandledException('Contact already exists with the same first name and last name.');
            }

            Contact con = new Contact(FirstName = firstName, LastName = lastName, Email = email, Phone = phone, AccountId = acc.Id);
            insert con;
            System.debug('new contact createrd');


        } catch (Exception ex) {
            throw new AuraHandledException('Error occurred while saving records: ' + ex.getMessage());
        }
    }
}