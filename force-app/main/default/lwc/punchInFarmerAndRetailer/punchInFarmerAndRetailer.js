import { LightningElement, api, wire } from 'lwc';
import getTodayPunchIn from '@salesforce/apex/PuchInFarmerAndRetailerHandler.getTodayPunchIn';

export default class PunchInStatus extends LightningElement {
    @api recordId;
    @api objectApiName;
    punchInTime;
    hasPunchIn = false;

    @wire(getTodayPunchIn, { recordId: '$recordId', objectApiName: '$objectApiName' })
    wiredVisit({ error, data }) {
        if (data) {
            if (data.Punch_In_Date_Time__c) {
                this.hasPunchIn = true;
                this.punchInTime = data.Punch_In_Date_Time__c;
            }
        } else if (error) {
            this.hasPunchIn = false;
            console.error(error);
        }
    }

    get punchInMessage() {
        if (this.hasPunchIn && this.punchInTime) {
            let dt = new Date(this.punchInTime);
            return `You punched in at ${dt.toLocaleString()}`;
        }
        return 'No Punch-In for today';
    }
}