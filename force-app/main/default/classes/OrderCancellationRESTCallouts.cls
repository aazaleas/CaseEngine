public class OrderCancellationRESTCallouts {
    private static final String endpoint = 'https://att16-dev-ed.develop.my.salesforce.com/services/apexrest/orderCancellation/';

    @AuraEnabled
    public static Order getOrderDetails(String orderId) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint + orderId + '?action=detail');
        req.setMethod('GET');
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        if (res.getStatusCode() == 200) {
            return (Order) JSON.deserialize(res.getBody(), Order.class);
        } else {
            return null;
        }
    }

    @AuraEnabled
    public static Order getOrder(String accountNumber) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint + '?action=search');
        req.setMethod('PATCH');
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(new Map<String, Object>{'AccountNumber' => accountNumber}));
        Http http = new Http();
        HttpResponse res;
        
        res = http.send(req);
        if (res.getStatusCode() == 200) {
            return (Order) JSON.deserialize(res.getBody(), Order.class);
        } else {
            return null;
        }
    }
    
    @AuraEnabled
    public static List<String> getCancellationReasonOptions(String orderId) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint + orderId + '?action=detail');
        req.setMethod('GET');
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        if(res.getStatusCode() == 200) {
            Order order = (Order) JSON.deserialize(res.getBody(), Order.class);
            if (order != null) {
                if (order.Account_Type__c == 'Network') {
                    return new List<String>{'No Network', 'Low Speed', 'Others'};
                } else if (order.Account_Type__c == 'Device') {
                    return new List<String>{'Wrong Order', 'Multiple Orders', 'Others'};
                }
            }
            return new List<String>{'No Network', 'Low Speed', 'Wrong Order', 'Multiple Orders', 'Others'};
        } else {
            return null;
        }
    }

    @AuraEnabled
    public static Order updateOrder(String orderId, String cancellationReason) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint + orderId + '?action=update');
        req.setMethod('PATCH');
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(new Map<String, String>{'orderId' => orderId, 'cancellationReason' => cancellationReason}));
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        if (res.getStatusCode() == 200) {
            return (Order) JSON.deserialize(res.getBody(), Order.class);
        } else {
            return null;
        }
    }

    @AuraEnabled
    public static void uncheckCancelling(String orderId){
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint + orderId + '?action=uncheck');
        req.setMethod('PATCH');
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        
        Http http = new Http();
        HttpResponse res = http.send(req);
    }  
}