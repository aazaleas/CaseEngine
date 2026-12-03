public with sharing class OrderCancellationController {

    @AuraEnabled
    public static Order getOrder(String accountNumber) {
        Order order;
        try {
            order = [SELECT Id, OrderNumber, Trying_to_Cancel__c FROM Order WHERE Account.AccountNumber = :accountNumber AND Order_Cancelled__c = False LIMIT 1];
            order.Trying_to_Cancel__c = True;
            update order;
        } catch (Exception e) {
            throw new AuraHandledException('No order found for this account number.');
        }
        return order;
    }

    @AuraEnabled
    public static Order orderDetails(String orderId){
        Order order;
        try {
            order = [SELECT Id, OrderNumber, Item_Name__c, Item_Description__c, Advance_Payment__c, Order_Summary__c, Account.AccountNumber FROM Order WHERE Id = :orderId LIMIT 1];
        }
         catch (Exception e) {
            throw new AuraHandledException('Error while retrieving order details: ' + e.getMessage());
        }
        return order;
    }

    @AuraEnabled
    public static List<String> getCancellationReasonOptions(String orderId) {
        Account acc;
        Order order;
        try {
            order = [SELECT Id, Account_Type__c, Account.AccountNumber FROM Order WHERE Id = :orderId LIMIT 1];
            acc = [SELECT Id, Account_Type__c FROM Account WHERE AccountNumber = :order.Account.AccountNumber LIMIT 1];

            if (acc != null && order != null) {
                if (acc.Account_Type__c == 'Network') {
                    return new List<String>{'No Network', 'Low Speed', 'Others'};
                } else if (acc.Account_Type__c == 'Device') {
                    return new List<String>{'Wrong Order', 'Multiple Orders', 'Others'};
                }
                order.Account_Type__c = acc.Account_Type__c;
                update order;
            }
        } catch (Exception e) {
            throw new AuraHandledException('No Account found for this account number.');
        }
                
        return new List<String>{'No Network', 'Low Speed', 'Wrong Order', 'Multiple Orders', 'Others'};
    }

    @AuraEnabled
    public static Order updateAccount(String orderId, String cancellationReason) {
        Order order;
        try {
            order = [SELECT Id, OrderNumber, Cancellation_Reason__c, Order_Cancelled__c, Trying_to_Cancel__c FROM Order WHERE Id = :orderId LIMIT 1];
            if (order != null) {
                order.Cancellation_Reason__c = cancellationReason;
                order.Order_Cancelled__c = true;
                order.Trying_to_Cancel__c = true;
                update order;
            }
        } catch (Exception e) {
            throw new AuraHandledException('Error updating the order: ' + e.getMessage());
        }
        return order;
    }

    @AuraEnabled
    public static void uncheckCancelling(String orderId){
        try {
            Order order = [SELECT Id, Trying_to_cancel__c FROM Order WHERE Id = :orderId AND Trying_to_Cancel__c = True LIMIT 1];
            order.Trying_to_cancel__c = False;
            update order;
        } catch (Exception e) {
            throw new AuraHandledException('Caould not uncehck Trying_to_cancel__c');
        }
    }
}