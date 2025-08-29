import { LightningElement,api,track } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
export default class FertilizerCalButton extends LightningElement {
    @track showTargetComponent = false;

    handleClick() {
        this.showTargetComponent = true;
    }

    handleClose() {
        this.showTargetComponent = false;
    }
}