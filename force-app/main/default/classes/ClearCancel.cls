public class ClearCancel {
    public static void cleanup(){
        List<Order> orders = [SELECT Id, Cancellation_Reason__c, Order_Cancelled__c, Trying_to_Cancel__c FROM Order];
        List<Order> updatedOrders = new List<Order>();
        
        for (Order order : orders) {
            order.Cancellation_Reason__c = null;
            order.Order_Cancelled__c = False;
            order.Trying_to_Cancel__c = False;
            
            updatedOrders.add(order);
        }   
        
        update updatedOrders;
    }
}

//ClearCancel.cleanup();