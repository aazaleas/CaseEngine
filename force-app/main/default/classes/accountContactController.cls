public with sharing class accountContactController {
    @AuraEnabled
    public static void createAccountContact(String accountName, String website, String firstName, String lastName, String email, String phone){
        try {

            Contact con = [SELECT Id FROM Contact WHERE FirstName = :firstName AND LastName = :lastName LIMIT 1];
            if (con != null){
                throw new AuraHandledException('Contact Already Exixts');
            }

            try{
                Account acc = [SELECT Id FROM Account WHERE Name = :accountName LIMIT 1];
                con = new Contact(FirstName = firstName, LastName = lastName, Email = email, Phone = phone, AccountId = acc.Id);
                insert con;
            } catch (Exception a) {
                Account acc = new Account(Name = accountName, WebSite = website);
                insert acc;

                con = new Contact(FirstName = firstName, LastName = lastName, Email = email, Phone = phone, AccountId = acc.Id);
                insert con;
            }
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}