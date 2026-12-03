import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import createAccountContact from '@salesforce/apex/accountContactController.createAccountContact';

export default class CreateAccountContact extends NavigationMixin(LightningElement) {
    accountName = '';
    website = '';
    firstName = '';
    lastName = '';
    email = '';
    phone = '';
    isAccountNameEmpty = true;
    isContactFirstNameEmpty = true;
    isContactLastNameEmpty = true;
    isContactEmailEmpty = true;

    handleInputChange(event) {

    }

    handleSave() {
        createAccountContact({ 
            accountName: this.accountName, 
            website: this.website,
            firstName: this.firstName,
            lastName: this.lastName,
            email: this.email,
            phone: this.phone
        })
        .then(result => {
            this.showToast('Success', 'Record created successfully', 'success');    
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: result.Id,
                    objectApiName: 'Contact',
                    actionName: 'view'
                }
            })
        })
        .catch(error => {
            this.showToast('Error', error , 'error');
        });
    }

    handleSaveAndNew() {
        this.handleSave();
        this.showToast('Success', 'Record created successfully', 'success');
        this.clearFormFields();
    }

    handleCancel() {
        this.clearFormFields();
    }

    clearFormFields() {
        this.accountName = '';
        this.website ='';
        this.firstName = '';
        this.lastName = '';
        this.email = '';
        this.phone ='';
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }
}