import { LightningElement, track } from 'lwc';
import getOrderCallout from '@salesforce/apex/OrderCancellationRESTCallouts.getOrder';
import { NavigationMixin } from 'lightning/navigation';

export default class OrderCancellationForm extends NavigationMixin(LightningElement) {

    ban = '';
    isbanEmpty = false;
    errorMsg = '';

    handleChange(event) {
        this.ban = event.target.value;
        this.isbanEmpty = this.ban === '';
        if (this.isbanEmpty) {
            this.errorMsg = 'Provide Account Number';
        } else {
            this.errorMsg = '';
        }
    }

    handleSearch(){
        Console.log('TRYING TO SUBMIT ban:', this.ban);
        getOrderCallout({ accountNumber: this.ban })
        .then(result => {
            Console.log('RESULT OF GETorder:', result);
            if(result){
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: result.Id,
                        objectApiName: 'Orders_Record_Page',
                        actionName: 'view'
                    },
                    state: {
                        c__orderNumber: result.OrderNumber,
                        c__ban: this.ban
                    }
                });
            } else {
                Console.log('ERROR in GET: ', this.error);
                this.error = 'No order found for this account number.';
            }
        })
        
        .catch(error => {
            this.error = error.body.message;
        });
    }
}