import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import orderDetails from '@salesforce/apex/OrderCancellationController.orderDetails';
import uncheckCancelling from '@salesforce/apex/OrderCancellationController.uncheckCancelling';
import callUncheckCancelling from '@salesforce/apex/OrderCancellationRESTCallouts.uncheckCancelling';

export default class OrderCancellationSummary extends NavigationMixin(LightningElement) {
    @api recordId;
    orderNumber;
    ban;
    itemSummary;

    readAloudText1 = `
    • This order has been cancelled. We've also cancelled any equipment associated with this order. 
    • You'll receive an email or text message confirming the cancellation.
    • If you have already made a payment, you'll be refunded to your original payment method in 5-10 business days.
    • Do you need help with anything else?`;
    
    readAloudText2 = `
    • This order has been cancelled. 
    • You should receive an Email or SMS text message confirming the cancellation. 
    • Do you need help with anything else?`;

    connectedCallback() {
        orderDetails({orderId: this.recordId})
        .then(result => {
            this.itemSummary = result.Order_Summary__c;
            this.orderNumber = result.OrderNumber;
            this.ban = result.Account.AccountNumber;
        })
        .catch(error => {
            console.error('Error retrieving order details:', error);
        });
    }

    handleReadAloud1() {
        const utterance = new SpeechSynthesisUtterance(this.readAloudText1);
        utterance.rate = 1; 
        utterance.pitch = 1; 
        utterance.volume = 1; 
        speechSynthesis.speak(utterance);
    }

    handleReadAloud2() {
        const utterance = new SpeechSynthesisUtterance(this.readAloudText2);
        utterance.rate = 1; 
        utterance.pitch = 1; 
        utterance.volume = 1; 
        speechSynthesis.speak(utterance);
    }

    handleClose() {
        callUncheckCancelling({orderId: this.recordId});
        this[NavigationMixin.Navigate]({
            type: 'standard__namedPage',
            attributes: {
                pageName: 'home'
            }
        }).then(() => {
            window.close();
        });
    }
}