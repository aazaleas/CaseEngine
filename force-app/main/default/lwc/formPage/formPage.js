import { LightningElement, track, api } from 'lwc';
import createRecords from '@salesforce/apex/FormPageController.createRecords';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AccountContactForm extends NavigationMixin(LightningElement) {
    name = '';
    firstName = '';
    lastName = '';
    email = '';
    website = '';
    phone = '';
    filename = '';
    isNameEmpty = false;
    isFirstNameEmpty = false;
    isLastNameEmpty = false;
    acceptedFormats = ['.pdf', '.png'];

    requiredInput(event) {
        const fieldName = event.target.label;
        const fieldValue = event.target.value;
        if (fieldName === 'Account Name') {
            this.name = fieldValue;
            this.isNameEmpty = fieldValue ? false : true;
        } else if (fieldName === 'Contact First Name') {
            this.firstName = fieldValue;
            this.isFirstNameEmpty = fieldValue ? false : true;
        } else if (fieldName === 'Contact Last Name') {
            this.lastName = fieldValue;
            this.isLastNameEmpty = fieldValue ? false : true;
        }
    }

    handleSave(){
        if (this.isNameEmpty || this.isFirstNameEmpty || this.isLastNameEmpty || this.isEmailEmpty) {
            this.showToast('Error', 'Fill all the required fields', 'error');
            return;
        }
        const {base64, filename} = this.fileData

        createRecords({
            accountName: this.name,
            contactFirstName: this.firstName,
            contactLastName: this.lastName,
            contactEmail: this.email,
            accountWebsite: this.website,
            contactPhoneNumber: this.phone,
            // fileName : filename,
            // fileContent : base64
            // fileContent : this.base64FileContent,
            // fileName : this.fileName
        })
        .then(result => {
            this.showToast('Success', 'Records created successfully', 'success');
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: result,
                    objectApiName: 'Contact',
                    actionName: 'view'
                }
            });
        })
        .catch(error => {
            if (error.body.message === 'Contact already exists') {
                this.showToast('Error', 'Contact already exists', 'error');
            } else if (error.body.message === 'Invalid file') {
                this.fileData = null;
                this.showToast('Error', 'Unable to upload file', 'error')
            }
        }).finally(() => {
            this.handleCancel();
        });
    }

    handleSaveAndNew(){
        if (this.isNameEmpty || this.isFirstNameEmpty || this.isLastNameEmpty || this.isEmailEmpty) {
            this.showToast('Error', 'Fill all the required fields', 'error');
            return;
        }
        const {base64, filename} = this.fileData

        createRecords({
            accountName: this.name,
            contactFirstName: this.firstName,
            contactLastName: this.lastName,
            contactEmail: this.email,
            accountWebsite: this.website,
            contactPhoneNumber: this.phone,
            // fileName : filename,
            // fileContent : base64
            // fileContent : this.base64FileContent,
            // fileName : this.fileName
        })
        .then(result => {
            console.log(result);
            this.showToast('Success', 'Records created successfully', 'success');
        })
        .catch(error => {
            if (error.body.message === 'Contact already exists') {
                this.showToast('Error', 'Contact already exists', 'error');
            } else if (error.body.message === 'Invalid file') {
                this.fileData = null;
                this.showToast('Error', 'Unable to upload file', 'error')
            }
        }).finally(() => {
            this.handleCancel();
        });
    }

    handleCancel() {
        this.name = null;
        this.firstName = null;
        this.lastName = null;
        this.email = null;
        this.website = null;
        this.phone = null;
        this.filename = null;
        this.fileData = null
        this.isNameEmpty = false;
        this.isFirstNameEmpty = false;
        this.isLastNameEmpty = false;
    }

    showToast(title, message, variant) {
        const toastEvent = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(toastEvent);
    }

    handleUploadFinished(event) {
        const uploadFiles = event.detail.files;
        let uploadFileNames = '';
        for(let i = 0; i < uploadedFiles.length; i++) {
            uploadFileNames += uploadFiles[i].name + ', ';
        }
        this.fileName = uploadFileNames;
    }

    // handleUploadFinished(event){
    //     const file = event.target.files[0];
    //     this.filename = file ? file.name : '';
    // }

    // handleUploadFinished(event){
    //     const file = event.target.files[0];
    //     this.filename = file ? file.name : '';
    //     if (file){
    //         const reader = new FileReader();
    //         reader.onload = () => {
    //             this.base64FileContent = reader.result.split(',')[1];
    //         };
    //         reader.readAsDataURL(file);
    //     }
    // }

    fileData
    openfileUpload(event) {
        const file = event.target.files[0]
        var reader = new FileReader()
        reader.onload = () => {
            var base64 = reader.result.split(',')[1]
            this.fileData = {
                'filename': file.name,
                'base64': base64,
            }
            console.log(this.fileData)
        }
        reader.readAsDataURL(file)
    }
}