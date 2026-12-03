import { LightningElement } from 'lwc';
import OpenModal from 'c/openVerifyAccountHolder';

export default class AuthenticateCustomer extends LightningElement {
    isButtonDisabled = true;
    authenticationType;

    get authenticationOption() {
        return [
            { label: 'One Time Pin (OTP)', value: 'One Time Pin (OTP)' },
            { label: 'Push Notification', value: 'Push Notification' },
        ];
    }

    handleValueChange(event) {
        this.authenticationType = event.target.value;
        this.isButtonDisabled = false;
    }

    handleSubmit() {
        OpenModal.handleSubmit();
    }

    handleCancel() {
        OpenModal.close();
    }
}