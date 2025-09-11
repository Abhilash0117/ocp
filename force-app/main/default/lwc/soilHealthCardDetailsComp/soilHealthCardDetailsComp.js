/**
 * Component Name : SoilHealthCardDetailsComp
 * Author         : Umesh Dadhaniya
 * Created Date   : 19-June-2025
 * Purpose        : 
 *   - Displays soil health card data with condition-based emoji indicators.
 *   - Fetches field values and metadata conditions via Apex.
 *   - Dynamically renders cards with color and emoji based on thresholds.
 */

import { LightningElement, api, track } from 'lwc';
import getCardDetails from '@salesforce/apex/SoilHealthCardDetailsCompController.getCardDetails';
import GREEN_SMILE from '@salesforce/resourceUrl/Green_Smile';
import YELLOW_SMILE from '@salesforce/resourceUrl/Yellow_Smile';
import RED_SMILE from '@salesforce/resourceUrl/Red_Smile';
import ORANGE_SMILE from '@salesforce/resourceUrl/Orange_Smile';
import GRAY_SMILE from '@salesforce/resourceUrl/Gray_Smile';

export default class SoilHealthCardDetailsComp extends LightningElement {
    @api recordId = 'a06HE00000Cb2APYAZ';
  

    @track address = '';
    @track testingDate = '';
    @track farmerName = '';
    @track farmerPhone = '';
    @track farmerAddress = '';
    @track plotSize = '';
    @track cropName = '';
    @track surveyNo = '';
    @track soilType = '';
    @track createdBy = '';
    @track createdDate = '';
    @track conditions = [];
    @track plotAddress = '';
    @track testCentreAddress = '';

    @track dap1;
    @track mop1;
    @track urea1;

    @track ssp;
    @track mop2;
    @track urea2;

    @track tsp;
    @track mop3;
    @track urea3;

    normalizeState(stateName) {
        if (!stateName) return null;

        const stateMap = {
            'AP': 'Andhra Pradesh',
            'AR': 'Arunachal Pradesh',
            'AS': 'Assam',
            'BR': 'Bihar',
            'CG': 'Chhattisgarh',
            'GA': 'Goa',
            'GJ': 'Gujarat',
            'HR': 'Haryana',
            'HP': 'Himachal Pradesh',
            'JH': 'Jharkhand',
            'KA': 'Karnataka',
            'KL': 'Kerala',
            'MP': 'Madhya Pradesh',
            'MH': 'Maharashtra',
            'MN': 'Manipur',
            'ML': 'Meghalaya',
            'MZ': 'Mizoram',
            'NL': 'Nagaland',
            'OD': 'Odisha',
            'PB': 'Punjab',
            'RJ': 'Rajasthan',
            'SK': 'Sikkim',
            'TN': 'Tamil Nadu',
            'TG': 'Telangana',
            'TR': 'Tripura',
            'UP': 'Uttar Pradesh',
            'UK': 'Uttarakhand',
            'WB': 'West Bengal'
        };

        return stateMap[stateName] || stateName;
    }

    normalizeCountry(countryCode) {
        if (!countryCode) return null;

        const countryMap = {
            'IN': 'India',
            'US': 'United States',
            'CA': 'Canada',
            'AU': 'Australia'
        };

        return countryMap[countryCode] || countryCode;
    }

    getFullCountryName(code) {
        const countries = {
            'IN': 'India',
            'US': 'United States',
            'AU': 'Australia',
        };
        return countries[code] || code;
    }

    emojiMap = {
        green: GREEN_SMILE,
        yellow: YELLOW_SMILE,
        red: RED_SMILE,
        orange: ORANGE_SMILE,
        gray: GRAY_SMILE
    };


    connectedCallback() {
        debugger;
        console.log('Record ID:', this.recordId);
        this.recordId = 'a06HE00000Cb2APYAZ';
         if(this.recordId) {
            this.loadCardData();
        } else {
            console.error('recordId is undefined');
        }

        // setTimeout(() => {
        //     if (this.recordId) {
        //         this.loadCardData();
        //     } else {
        //         console.error('recordId is undefined in connectedCallback');
        //     }
        // }, 1000);
    }


    renderedCallback() {
        debugger;
        if (this.isLoaded) return;

        const STYLE = document.createElement("style");
        STYLE.innerText = `
            .uiModal--medium .modal-container {
                width: 100% !important;
                max-width: 1250px !important;
                min-width: 600px;
                max-height: 100%;
                min-height: 480px;
            }
        `;
        this.template.querySelector('lightning-card')?.appendChild(STYLE);
        this.isLoaded = true;
        this.loadCardData();
    }

    loadCardData() {
        debugger;
        try {

            getCardDetails({ recordId: this.recordId })
            .then(result => {
                //this.parseCardData(result);   // or your existing parsing logic

                const r = result.card;
                this.conditions = (result.conditions || []).map(item => {
                    return {
                        ...item,
                        cssClass: `sample-card ${item.conditionLevel}`,
                        emojiUrl: this.emojiMap[item.conditionLevel] || this.emojiMap.gray,
                        label: this.formatLabel(item.label),
                        range: item.matchedRange || '',
                        isGray: item.conditionLevel === 'gray'
                    };
                });

                this.createdBy = r.CreatedBy?.Name || '';
                this.createdDate = r.CreatedDate
                    ? new Date(r.CreatedDate).toLocaleString('en-IN', { year: 'numeric', month: 'short', day: 'numeric', hour: '2-digit', minute: '2-digit' })
                    : '';

                const street = r.Address__Street__s || '';
                const city = r.Address__City__s || '';
                const state = r.Address__StateCode__s || '';
                const postal = r.Address__PostalCode__s || '';
                const country = r.Address__CountryCode__s || '';
                this.address = [street, city, state, postal, country].filter(Boolean).join(', ');

                const plotStreet = r.Soil_Sample__r?.Farmer__r?.Plot_Address__Street__s || '';
                console.log('plotStreet', plotStreet);
                const plotCity = r.Soil_Sample__r?.Farmer__r?.Plot_Address__City__s || '';
                console.log('plotCity', plotCity);
                const plotState = this.normalizeState(r.Soil_Sample__r.Farmer__r.Plot_Address__StateCode__s);
                console.log('plotState', plotState);
                const plotPostal = r.Soil_Sample__r?.Farmer__r?.Plot_Address__PostalCode__s || '';
                console.log('plotPostal', plotPostal);
                const plotCountry = this.normalizeCountry(r.Soil_Sample__r.Farmer__r.Plot_Address__CountryCode__s);
                console.log('plotCountry', plotCountry);
                this.plotAddress = [plotStreet, plotCity, plotState, plotPostal, plotCountry].filter(Boolean).join(', ');
                console.log('this.plotAddress', this.plotAddress);

                this.testCentreAddress = r.Soil_Sample__r?.Test_Centre_Address__c || 'N/A';

                const rawDate = r?.Soil_Sample__r?.Sample_Collection_Date_Time__c;
                this.testingDate = rawDate
                    ? new Date(rawDate).toLocaleDateString('en-IN', { year: 'numeric', month: 'long', day: 'numeric' })
                    : 'N/A';

                this.farmerName = r.Soil_Sample__r?.Farmer__r?.Name || '';
                this.farmerPhone = r.Soil_Sample__r?.Farmer__r?.Mobile_Number__c || '';
                const fStreet = r.Soil_Sample__r?.Farmer__r?.Address__Street__s || '';
                const fCity = r.Soil_Sample__r?.Farmer__r?.Address__City__s || '';
                const fState = this.normalizeState(r.Soil_Sample__r.Farmer__r.Address__StateCode__s);
                console.log('fState======>', fState);
                const fPostal = r.Soil_Sample__r?.Farmer__r?.Address__PostalCode__s || '';
                const fCountry = this.normalizeCountry(r.Soil_Sample__r.Farmer__r.Address__CountryCode__s);
                console.log('fCountry======>', fCountry);
                this.farmerAddress = [fStreet, fCity, fState, fPostal, fCountry].filter(Boolean).join(', ');
                this.cropName = r.Soil_Sample__r?.Crop__c || 'N/A';
                this.plotSize = r.Soil_Sample__r.Land_Size_Area_acre_ha__c || 'N/A';
                this.soilType = r.Soil_Sample__r.Soil_Type__c || 'N/A';
                this.surveyNo = r.Soil_Sample__r.Farmer__r.Survey_No__c || 'N/A';

                this.dap1 = r.DAP__c != null ? r.DAP__c : 'N/A';
                this.mop1 = r.MOP_1__c != null ? r.MOP_1__c : 'N/A';
                this.urea1 = r.Urea_1__c != null ? r.Urea_1__c : 'N/A';

                this.ssp = r.SSP__c != null ? r.SSP__c : 'N/A';
                this.mop2 = r.MOP_2__c != null ? r.MOP_2__c : 'N/A';
                this.urea2 = r.Urea_2__c != null ? r.Urea_2__c : 'N/A';

                this.tsp = r.TSP__c != null ? r.TSP__c : 'N/A';
                this.mop3 = r.MOP_3__c != null ? r.MOP_3__c : 'N/A';
                this.urea3 = r.Urea_3__c != null ? r.Urea_3__c : 'N/A';
            })
            .catch(error => {
                console.error('Error loading card data:', error);
            });

           //const result = await getCardDetails({ recordId: this.recordId });
           

            

        } catch (error) {
            console.error('Error loading card data:', error);
        }
    }

    formatLabel(label) {
        return label?.replace(/_/g, ' ')?.replace(/\b\w/g, c => c.toUpperCase()) || '';
    }
}