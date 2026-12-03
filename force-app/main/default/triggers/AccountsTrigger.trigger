trigger AccountsTrigger on Account (after insert, after update) {
/*
    if (trigger.isAfter){
        if (trigger.isInsert || trigger.isUpdate){
            List<Order> updatedOrders = new List<Order>();
            for (Account acc : trigger.new) {
                List<Order> ord = [SELECT Id, Account_Type__c FROM Order WHERE Account.AccountNumber =: acc.AccountNumber];
                for (Order o : ord){
                    o.Account_Type__c = acc.Account_Type__c;
                    updatedOrders.add(o);  
                }
            }
            update updatedOrders;
        }
    }
*/
}