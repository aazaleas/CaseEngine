import { LightningElement } from 'lwc';
export default class LightningInput extends LightningElement {


    handlechange(event) {
        this.enteredSSN = event.target.value;

        response = 268;

        const ssnInputField = this.template.querySelector('.ssnInput');
        if (response === 268) {
            console.log('CUSTOM VALIDITY ERROR');
            ssnInputField.setCustomValidity("Not verified, No more attempts available.");
        }
    }
}