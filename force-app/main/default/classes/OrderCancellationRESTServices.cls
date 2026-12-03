@RestResource(urlMapping='/orderCancellation/*')
global class OrderCancellationRESTServices {

    @HttpGet
    global static void handleGetRequests() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String orderId = req.requestURI.substring(req.requestURI.lastIndexOf('/') + 1);
        Map<String, String> params = (Map<String, String>)req.params;
   		String action = params.get('action');
		
        if (action == 'detail') {
            getOrderDetails(orderId);
        } else {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf('Invalid GET action specified.');
        }
    }

    @HttpPatch
    global static void handlePatchRequests() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String orderId = req.requestURI.substring(req.requestURI.lastIndexOf('/') + 1);
        Map<String, String> params = (Map<String, String>)req.params;
   		String action = params.get('action');
        
        if (action == 'search') {
            String requestBody = req.requestBody.toString();
            getOrder(requestBody);
        } else if (action == 'update') {
            updateOrder(req.requestBody.toString());
        } else if (action == 'uncheck') {
            uncheckCancelling(orderId);
        } else {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf('Invalid PATCH action specified.');
        }
    }
    
    global static void getOrder(String requestBody) {
        RestResponse res = RestContext.response;
        try {
            Map<String, Object> params = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
            String accountNumber = (String) params.get('AccountNumber');

            Order order = [SELECT Id, OrderNumber, Trying_to_Cancel__c FROM Order WHERE Account.AccountNumber = :accountNumber AND Order_Cancelled__c = False LIMIT 1];
            
            if (order == null) {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf('Order not found.');
            } else {
                order.Trying_to_Cancel__c = True;
            	update order;
                res.statusCode = 200;
                res.responseBody = Blob.valueOf(JSON.serialize(order));
            }
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('Error retrieving order: ' + e.getMessage());
        }
    }
    
    global static void getOrderDetails(String orderId) {
        RestResponse res = RestContext.response;
        if (orderId == null) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf('Order ID is required.');
            return;
        }

        try {
            Order order = [SELECT Id, OrderNumber, Account_Type__c, Item_Name__c, Item_Description__c, Advance_Payment__c, Order_Summary__c, Account.AccountNumber FROM Order WHERE Id = :orderId LIMIT 1];
            
            if (order == null) {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf('Order not found.');
            } else {
                res.statusCode = 200;
                res.responseBody = Blob.valueOf(JSON.serialize(order));
            }
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('Error retrieving order: ' + e.getMessage());
        }
    }    

    global static void updateOrder(String requestBody) {
        RestResponse res = RestContext.response;
        try {
            Map<String, Object> params = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
            String orderId = (String) params.get('orderId');
            String cancellationReason = (String) params.get('cancellationReason');
            Order order = [SELECT Id, OrderNumber, Cancellation_Reason__c, Order_Cancelled__c FROM Order WHERE Id = :orderId LIMIT 1];
            
            if (order != null) {
                order.Cancellation_Reason__c = cancellationReason;
                order.Order_Cancelled__c = true;
                update order;
                res.responseBody = Blob.valueOf(JSON.serialize(order));
                res.statusCode = 200;
            } else {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf('Order not found.');
            }
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('Error updating the order: ' + e.getMessage());
        }
    }
    
    global static void uncheckCancelling(String orderId) {        
        RestResponse res = RestContext.response;
        try {
            Order order = [SELECT Id, Trying_to_Cancel__c FROM Order WHERE Id = :orderId LIMIT 1];
            
            if (order != null) {
                order.Trying_to_Cancel__c = false;
                update order;
                res.responseBody = Blob.valueOf(JSON.serialize(order));
                res.statusCode = 200;
            } else {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf('Order not found.');
            }
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('Error updating the order: ' + e.getMessage());
        }
    }
}