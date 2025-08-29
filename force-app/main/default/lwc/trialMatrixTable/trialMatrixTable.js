import { LightningElement, api, track ,wire} from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import getMatrixData from '@salesforce/apex/TrialMatrixTableController.getMatrixData';

export default class trialMatrixTable extends LightningElement {
      recordId;

    @track cropName;
    @track fertilizers = [];
    @track parameters = [];
    @track plotTreatments15 = [];
    @track plotTreatments30 = [];
    @track plotTreatments60 = [];
    @track plotTreatments90 = [];
    @track plotTreatments120 = [];
    @track plotTreatments180 = [];
    @track plotTreatments300 = [];

    @track fertilizerMatrix = [];
    @track parameterMatrix = [];

    @wire(CurrentPageReference)
    getPageRef(pageRef) {
        debugger;
        if (pageRef?.state?.c__recordId) {
            this.recordId = pageRef.state.c__recordId;
            console.log('Received RecordId --> ' + this.recordId);
            this.loadAllMatrixData();
        }
    }

   
    connectedCallback() {
    console.log(' connectedCallback called with recordId:', this.recordId);
    console.log(' connectedCallback called');
    debugger;

    // Run after 500ms delay
    setTimeout(() => {
        this.loadAllMatrixData();
    }, 500);
}


    loadAllMatrixData() {
    console.log('➡ loadAllMatrixData started');
    getMatrixData({ trialId: this.recordId })
        .then((data) => {
            console.log(' Data received:', data);

            this.cropName = data.crop;
            console.log(' Crop Name:', this.cropName);

            this.fertilizers = data.fertilizers;
            console.log(' Fertilizers:', this.fertilizers);

            this.parameters = data.parameters;
            console.log(' Parameters:', this.parameters);

            
            this.plotTreatments15 = data.plotTreatments;
            this.plotTreatments30 = data.plotTreatments;
            this.plotTreatments60 = data.plotTreatments;
            this.plotTreatments90 = data.plotTreatments;
            this.plotTreatments120 = data.plotTreatments;
            this.plotTreatments180 = data.plotTreatments;
            this.plotTreatments300 = data.plotTreatments;
            console.log(' Plot Treatments for 15, 30, 60, 90,120, 180, 300:', 
                this.plotTreatments15, 
                this.plotTreatments30, 
                this.plotTreatments60, 
                this.plotTreatments90,
                this.plotTreatments120, 
                this.plotTreatments180,
                this.plotTreatments300);
            const fertRateMap15 = {};
            const fertRateMap30 = {};
            const fertRateMap60 = {};
            const fertRateMap90 = {};
            const fertRateMap120 = {};
            const fertRateMap180 = {};
            const fertRateMap300 = {};

            data.fertilizerApplications15.forEach((fa) => {
                const key = `${fa.Plot_Treatment__c}-${fa.Fertilizer__c}`;
                fertRateMap15[key] = fa.Application_Rate__c;
                console.log(` Fertilizer Rate Map for 15-day section ${fa.Plot_Treatment__c}-${fa.Fertilizer__c}:`, fa.Application_Rate__c);
            });

            data.fertilizerApplications30.forEach((fa) => {
                const key = `${fa.Plot_Treatment__c}-${fa.Fertilizer__c}`;
                fertRateMap30[key] = fa.Application_Rate__c;
                console.log(` Fertilizer Rate Map for 30-day section ${fa.Plot_Treatment__c}-${fa.Fertilizer__c}:`, fa.Application_Rate__c);
            });

            data.fertilizerApplications60.forEach((fa) => {
                const key = `${fa.Plot_Treatment__c}-${fa.Fertilizer__c}`;
                fertRateMap60[key] = fa.Application_Rate__c;
                console.log(` Fertilizer Rate Map for 60-day section ${fa.Plot_Treatment__c}-${fa.Fertilizer__c}:`, fa.Application_Rate__c);
            });

            data.fertilizerApplications90.forEach((fa) => {
                const key = `${fa.Plot_Treatment__c}-${fa.Fertilizer__c}`;
                fertRateMap90[key] = fa.Application_Rate__c;
                console.log(` Fertilizer Rate Map for 90-day section ${fa.Plot_Treatment__c}-${fa.Fertilizer__c}:`, fa.Application_Rate__c);
            });

             data.fertilizerApplications120.forEach((fa) => {
                const key = `${fa.Plot_Treatment__c}-${fa.Fertilizer__c}`;
                fertRateMap120[key] = fa.Application_Rate__c;
                console.log(` Fertilizer Rate Map for120-day section ${fa.Plot_Treatment__c}-${fa.Fertilizer__c}:`, fa.Application_Rate__c);
            });

             data.fertilizerApplications180.forEach((fa) => {
                const key = `${fa.Plot_Treatment__c}-${fa.Fertilizer__c}`;
                fertRateMap180[key] = fa.Application_Rate__c;
                console.log(` Fertilizer Rate Map for 180-day section ${fa.Plot_Treatment__c}-${fa.Fertilizer__c}:`, fa.Application_Rate__c);
            });

             data.fertilizerApplications300.forEach((fa) => {
                const key = `${fa.Plot_Treatment__c}-${fa.Fertilizer__c}`;
                fertRateMap300[key] = fa.Application_Rate__c;
                console.log(` Fertilizer Rate Map for 300-day section ${fa.Plot_Treatment__c}-${fa.Fertilizer__c}:`, fa.Application_Rate__c);
            });

            const paramRateMap15 = {};
            const paramRateMap30 = {};
            const paramRateMap60 = {};
            const paramRateMap90 = {};
            const paramRateMap120 = {};
            const paramRateMap180 = {};
            const paramRateMap300 = {};

            data.parameterApplications15.forEach((pa) => {
                const key = `${pa.Plot_Treatment__c}-${pa.Parameter__c}`;
                paramRateMap15[key] = pa.Application_Rate__c;
                console.log(` Parameter Rate Map for 15-day section ${pa.Plot_Treatment__c}-${pa.Parameter__c}:`, pa.Application_Rate__c);
            });

            data.parameterApplications30.forEach((pa) => {
                const key = `${pa.Plot_Treatment__c}-${pa.Parameter__c}`;
                paramRateMap30[key] = pa.Application_Rate__c;
                console.log(` Parameter Rate Map for 30-day section ${pa.Plot_Treatment__c}-${pa.Parameter__c}:`, pa.Application_Rate__c);
            });

            data.parameterApplications60.forEach((pa) => {
                const key = `${pa.Plot_Treatment__c}-${pa.Parameter__c}`;
                paramRateMap60[key] = pa.Application_Rate__c;
                console.log(` Parameter Rate Map for 60-day section ${pa.Plot_Treatment__c}-${pa.Parameter__c}:`, pa.Application_Rate__c);
            });

            data.parameterApplications90.forEach((pa) => {
                const key = `${pa.Plot_Treatment__c}-${pa.Parameter__c}`;
                paramRateMap90[key] = pa.Application_Rate__c;
                console.log(` Parameter Rate Map for 90-day section ${pa.Plot_Treatment__c}-${pa.Parameter__c}:`, pa.Application_Rate__c);
            });

             data.parameterApplications120.forEach((pa) => {
                const key = `${pa.Plot_Treatment__c}-${pa.Parameter__c}`;
                paramRateMap120[key] = pa.Application_Rate__c;
                console.log(` Parameter Rate Map for 120-day section ${pa.Plot_Treatment__c}-${pa.Parameter__c}:`, pa.Application_Rate__c);
            });

             data.parameterApplications180.forEach((pa) => {
                const key = `${pa.Plot_Treatment__c}-${pa.Parameter__c}`;
                paramRateMap180[key] = pa.Application_Rate__c;
                console.log(` Parameter Rate Map for 180-day section ${pa.Plot_Treatment__c}-${pa.Parameter__c}:`, pa.Application_Rate__c);
            });

             data.parameterApplications300.forEach((pa) => {
                const key = `${pa.Plot_Treatment__c}-${pa.Parameter__c}`;
                paramRateMap300[key] = pa.Application_Rate__c;
                console.log(` Parameter Rate Map for 300-day section ${pa.Plot_Treatment__c}-${pa.Parameter__c}:`, pa.Application_Rate__c);
            });
            const buildRates = (entityId, isFertilizer, dayRange) => {
                const plotTreatments = this[`plotTreatments${dayRange}`];
                const rateMap = isFertilizer
                    ? (dayRange === 15 ? fertRateMap15 
                    : (dayRange === 30 ? fertRateMap30 
                    : (dayRange === 60 ? fertRateMap60 
                    : (dayRange === 90 ? fertRateMap90
                    : (dayRange === 120 ? fertRateMap120
                    : (dayRange === 180 ? fertRateMap180
                    : (dayRange === 300 ? fertRateMap300 : {})))))))
                : (dayRange === 15 ? paramRateMap15 
                    : (dayRange === 30 ? paramRateMap30 
                    : (dayRange === 60 ? paramRateMap60 
                    : (dayRange === 90 ? paramRateMap90
                    : (dayRange === 120 ? paramRateMap120
                    : (dayRange === 180 ? paramRateMap180
                    : (dayRange === 300 ? paramRateMap300 : {})))))));

                return plotTreatments.map((plot) => {
                    const key = `${plot.Id}-${entityId}`;
                    const rate = rateMap[key]; 
                    return rate || ' '; 
                });
            };

            this.fertilizerMatrix = this.fertilizers.map((fert) => {
                return {
                    id: fert.Id,
                    name: fert.Name,
                    rates: [
                        ...buildRates(fert.Id, true, 15),
                        ...buildRates(fert.Id, true, 30),
                        ...buildRates(fert.Id, true, 60),
                        ...buildRates(fert.Id, true, 90),
                        ...buildRates(fert.Id, true, 120),
                        ...buildRates(fert.Id, true, 180),
                        ...buildRates(fert.Id, true, 300),
                    ],
                };
            });

            this.parameterMatrix = this.parameters.map((param) => {
                return {
                    id: param.Id,
                    name: param.Name,
                    rates: [
                        ...buildRates(param.Id, false, 15),
                        ...buildRates(param.Id, false, 30),
                        ...buildRates(param.Id, false, 60),
                        ...buildRates(param.Id, false, 90),
                        ...buildRates(param.Id, false, 120),
                        ...buildRates(param.Id, false, 180),
                        ...buildRates(param.Id, false, 300),
                    ],
                };
            });

        })
        .catch((error) => {
            console.error('⚠ Error loading matrix data', error);
        });
}

}