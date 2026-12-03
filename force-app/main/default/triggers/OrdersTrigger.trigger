trigger OrdersTrigger on Order (before insert, before update) {
    if (trigger.isInsert || trigger.isUpdate){
        if (trigger.isBefore){
            for (Order ord : trigger.new){
                Account acc = [SELECT Id, Account_Type__c FROM Account WHERE Id = :ord.AccountId LIMIT 1];
                ord.Account_Type__c = acc.Account_Type__c;
            }
        }
    }
}