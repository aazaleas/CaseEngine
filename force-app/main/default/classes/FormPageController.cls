public with sharing class FormPageController {
    
    @AuraEnabled(cacheable=false)
    public static Id createRecords(String accountName, String contactFirstName, String contactLastName, String contactEmail, String accountWebsite, String contactPhoneNumber) {
        Id newRecordId;
        
        List<Contact> existingContacts = [SELECT Id FROM Contact WHERE FirstName = :contactFirstName AND LastName = :contactLastName LIMIT 1];
        
        if (!existingContacts.isEmpty()) {
            throw new AuraHandledException('Contact already exists');
        }
        
        try {
            Account existingAccount = [SELECT Id FROM Account WHERE Name = :accountName LIMIT 1];
            newRecordId = createContact(accountName, contactFirstName, contactLastName, contactEmail, existingAccount.Id, contactPhoneNumber);
        } catch(Exception ex) {
            System.debug(ex);
            Account newAccount = new Account(Name = accountName, Website = accountWebsite);
            insert newAccount;
            newRecordId = createContact(accountName, contactFirstName, contactLastName, contactEmail, newAccount.Id, contactPhoneNumber);
        }
        
        return newRecordId;
    }
    
    private static Id createContact(String accountName, String contactFirstName, String contactLastName, String contactEmail, Id accountId, String contactPhoneNumber) {
        Contact newContact = new Contact(FirstName = contactFirstName, LastName = contactLastName, Email = contactEmail, AccountId = accountId, Phone = contactPhoneNumber);
        insert newContact;
        return newContact.Id;
    }
}