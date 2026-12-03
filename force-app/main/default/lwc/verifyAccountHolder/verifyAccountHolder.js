import LightningModal from 'lightning/modal';

export default class MyModal extends LightningModal {
    isButtonDisabled = true;
    INPUT_PATTERN = /^\d{4}$/;
    enteredSSN;
    showAuthenticate = false;

    handleValueChange(event) {
        this.enteredSSN = event.target.value;
        if (this.enteredSSN.match(this.INPUT_PATTERN)) {
            this.isButtonDisabled = false;
        }else {
            this.isButtonDisabled = true;
        }
    }

    handleSubmit() {
        this.dispatchEvent(new CustomEvent('submit'));
        this.close('Submit');
    }

    handleCancel() {
        this.close('Cancel');
    }
}