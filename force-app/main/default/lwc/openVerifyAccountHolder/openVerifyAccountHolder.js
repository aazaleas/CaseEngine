import { LightningElement } from 'lwc';
import MyModal from 'c/verifyAccountHolder';

export default class MyApp extends LightningElement {
    showAuthenticate = false;
    showModalLink = true;

    async handleClick() {
        const result = await MyModal.open({
            size: 'large',
            description: 'Accessible description of modal\'s purpose',
            content: 'Passed into content api',
        });
        console.log(result);
        if (result === 'Submit') {
            this.showAuthenticate = true;
        }
    }

    handleSubmit() {
        this.showAuthenticate = false;
        this.showModalLink = false;
    }

    close() {
        this.showAuthenticate = false;
        this.showModalLink = false;
    }
}