import { LightningElement, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';
import getOrderDetailsCallout from '@salesforce/apex/OrderCancellationRESTCallouts.getOrderDetails';
import getCancellationReasonOptionsCallout from '@salesforce/apex/OrderCancellationRESTCallouts.getCancellationReasonOptions';
import updateOrderCallout from '@salesforce/apex/OrderCancellationRESTCallouts.updateOrder';
import uncheckCancellingCallout from '@salesforce/apex/OrderCancellationRESTCallouts.uncheckCancelling';




export default class OrderCancellationPage extends NavigationMixin(LightningElement) {
    @api recordId;
    orderNumber;
    ban;
    itemName;
    itemDesc;
    preAmount;
    selectedReason;
    formattedDate;
    isSubmitDisabled = true;
    @track reasonOptions = []; 

    connectedCallback() {
        getOrderDetailsCallout({orderId : this.recordId})
        .then(result => {
            this.orderNumber = result.OrderNumber;
            this.ban = result.Account.AccountNumber;
            this.itemName = result.Item_Name__c; 
            this.itemDesc = result.Item_Description__c; 
            this.preAmount = result.Advance_Payment__c;
        })
        .catch(error => {
            console.error('Error retrieving order details:', error);
        });

        getCancellationReasonOptionsCallout({ orderId: this.recordId })
        .then(result => {
            this.reasonOptions = result.map(reason => ({
                label: reason,
                value: reason
            }));
        })
        .catch(error => {
            console.error('Error fetching cancellation reasons:', error);
        });

        let today = new Date();
        let day = String(today.getDate()).padStart(2, '0');
        let month = String(today.getMonth() + 1).padStart(2, '0');
        let year = today.getFullYear();
        this.formattedDate = `${day}/${month}/${year}`;
    }

    handleReasonChange(event) {
        this.selectedReason = event.target.value;
        this.isSubmitDisabled = false;
    }

    handleSubmit() {
        updateOrderCallout({ orderId: this.recordId, cancellationReason: this.selectedReason })
        .then(() => {
            getRecordNotifyChange([{ recordId: this.recordId }]);
                this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.recordId,
                    objectApiName: 'Orders_Record_Page', 
                    actionName: 'view'
                }
            });
        })
        .catch(error => {
            console.error('Error updating order:', error);
        });
    }

    handleCancel() {
        uncheckCancellingCallout({orderId: this.recordId});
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