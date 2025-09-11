import { LightningElement, api, wire } from 'lwc';
import getTodayPunchIn from '@salesforce/apex/PuchInFarmerAndRetailerHandler.getTodayPunchIn';
import getObjectApiNameFromId from '@salesforce/apex/PuchInFarmerAndRetailerHandler.getObjectApiNameFromId';

export default class PunchInStatus extends LightningElement {
    @api recordId;
    @api objectApiName;
    punchInTime;
    hasPunchIn = false;

    connectedCallback(){
        debugger;
        setTimeout(() => {
            console.log('Record Id: '+this.recordId);
            console.log('recordId====================>'+this.recordId);
            console.log('objectApiName===================>'+this.objectApiName);
            if (this.recordId) {
                this.loadObjectApiNameAndPunchInData();
            }
        }, 500);
    }

    // @wire(getTodayPunchIn, { recordId: '$recordId', objectApiName: '$objectApiName' })
    // wiredVisit({ error, data }) {
    //     console.log('recordId====================>'+this.recordId);
    //     console.log('objectApiName===================>'+this.objectApiName);
    //     if (data) {
    //         if (data.Punch_In_Date_Time__c) {
    //             this.hasPunchIn = true;
    //             this.punchInTime = data.Punch_In_Date_Time__c;
    //         }
    //     } else if (error) {
    //         this.hasPunchIn = false;
    //         console.error(error);
    //     }
    // }

    async loadObjectApiNameAndPunchInData() {
        try {
            let finalObjectApiName = this.objectApiName;
            console.log('finalObjectApiName============>'+finalObjectApiName);
            console.log('typeof finalObjectApiName=====>'+typeof finalObjectApiName);
            
            // If objectApiName not provided, get it from Apex
            if ((typeof finalObjectApiName === 'undefined' || finalObjectApiName === null || finalObjectApiName === '') && this.recordId) {
                finalObjectApiName = await getObjectApiNameFromId({ recordId: this.recordId });
                console.log('Retrieved objectApiName from Apex: ' + finalObjectApiName);
            }

            if (finalObjectApiName) {
                const punchInData = await getTodayPunchIn({ 
                    recordId: this.recordId, 
                    objectApiName: finalObjectApiName 
                });
                
                if (punchInData && punchInData.Punch_In_Date_Time__c) {
                    this.hasPunchIn = true;
                    this.punchInTime = punchInData.Punch_In_Date_Time__c;
                } else {
                    this.hasPunchIn = false;
                    this.punchInTime = null;
                }
            }
        } catch (error) {
            this.hasPunchIn = false;
            console.error('Error: ', error);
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