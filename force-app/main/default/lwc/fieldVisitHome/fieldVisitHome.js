import { LightningElement, track } from 'lwc';
import OCPLogo from '@salesforce/resourceUrl/OCPLogo';
import OCPHeaderBG from '@salesforce/resourceUrl/OCPHeaderBG';
import getTodayVisitStatus from '@salesforce/apex/DayVisitController.getTodayVisitStatus';
import getDayVisitAndVisitsByDate from '@salesforce/apex/DayVisitController.getDayVisitAndVisitsByDate';
import endDayVisit from '@salesforce/apex/DayVisitController.endDayVisit';
import createDayVisitPlan from '@salesforce/apex/DayVisitController.createDayVisitPlan';
import createVisitForToday from '@salesforce/apex/DayVisitController.createVisitForToday';
import getFarmersByVisitId from '@salesforce/apex/DayVisitController.getFarmersByVisitId';
import getAccountsByVisitId from '@salesforce/apex/DayVisitController.getAccountsByVisitId';
import checkoutVisit from '@salesforce/apex/DayVisitController.checkoutVisit';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class OcpHeader extends LightningElement {
    logoUrl = OCPLogo;
    bgStyle = `background-image: url(${OCPHeaderBG}); background-size: cover; background-position: center; background-repeat: no-repeat; min-height: 100vh;`;

    selectedDate = new Date();
    dateOffset = 0;

    @track startDisabled = false;
    @track endDisabled = false;
    @track showCreateVisit = false;
    @track createdVisitId = null;
    @track todayVisits = [];
    @track showCreateVisitCard = false;
    @track noVisitDataMessage = '';

    @track isFarmerTab = true;
    @track isAccountTab = false;

    @track selectedVisitId = null;
    @track selectedVisitName = '';

    @track showCheckoutModal = false;
    @track checkoutVisitId = null;

    @track farmerList = [];
    @track accountList = [];

    renderedCallback() {
        if (this._hasRendered) return;
        this._hasRendered = true;
        this.fetchVisitsForDate(new Date());
    }

    /*fetchVisitsForDate(dateObj) {
        const formattedDate = dateObj.toISOString().slice(0, 10);
        const today = new Date();
        const isToday = dateObj.toDateString() === today.toDateString();
        const isFuture = dateObj > today;
        const isPast = dateObj < today && !isToday;

        getDayVisitAndVisitsByDate({ selectedDate: formattedDate })
            .then((result) => {
                if (result.hasDayVisit) {
                    this.todayVisits = result.visits.map(v => ({
                        ...v,
                        formattedPunchIn: this.formatDateTime(v.Punch_In_Date_Time__c),
                        formattedPunchOut: this.formatDateTime(v.Punch_Out_Date_Time__c),
                        cardClass: 'visit-card'
                    }));
                    this.showCreateVisitCard = true;
                    this.noVisitDataMessage = '';
                } else {
                    this.todayVisits = [];
                    this.showCreateVisitCard = false;
                    this.noVisitDataMessage = 'No data found for this date. Enjoy your day!';
                }

                if (isPast || isFuture) {
                    this.startDisabled = true;
                    this.endDisabled = true;
                    this.showCreateVisit = false;
                } else {
                    getTodayVisitStatus().then((status) => {
                        this.startDisabled = status.hasStarted;
                        this.endDisabled = status.hasEnded;
                        this.showCreateVisit = status.hasStarted && !status.hasEnded;
                    });
                }
            })
            .catch((error) => {
                console.error('Error fetching visits:', error);
            });
    }*/
    /*fetchVisitsForDate(dateObj) {
    const formattedDate = dateObj.toISOString().slice(0, 10);
    const today = new Date();
    const isToday = dateObj.toDateString() === today.toDateString();
    const isFuture = dateObj > today;
    const isPast = dateObj < today && !isToday;

    getDayVisitAndVisitsByDate({ selectedDate: formattedDate })
        .then((result) => {
            // Visit cards
            if (result.hasDayVisit) {
                this.todayVisits = result.visits.map(v => ({
                    ...v,
                    formattedPunchIn: this.formatDateTime(v.Punch_In_Date_Time__c),
                    formattedPunchOut: this.formatDateTime(v.Punch_Out_Date_Time__c),
                    cardClass: 'visit-card'
                }));
                this.showCreateVisitCard = true;
                this.noVisitDataMessage = '';
            } else {
                this.todayVisits = [];
                this.showCreateVisitCard = false;
                this.noVisitDataMessage = 'No data found for this date. Enjoy your day!';
            }

            // 👇 Handle button visibility
            if (isPast || isFuture) {
                this.startDisabled = true;
                this.endDisabled = true;
                this.showCreateVisit = false;
            } else {
                // It's TODAY
                if (!result.hasDayVisit) {
                    // ✅ No Day Visit created yet
                    this.startDisabled = false;
                    this.endDisabled = true;
                    this.showCreateVisit = false;
                } else {
                    // ✅ Day Visit already exists → use actual status
                    getTodayVisitStatus().then((status) => {
                        this.startDisabled = status.hasStarted;
                        this.endDisabled = status.hasEnded;
                        this.showCreateVisit = status.hasStarted && !status.hasEnded;
                    });
                }
            }
        })
        .catch((error) => {
            console.error('Error fetching visits:', error);
        });
}*/

    fetchVisitsForDate(dateObj) {
        debugger;
        const formattedDate = dateObj.toISOString().slice(0, 10);
        const today = new Date();
        const isToday = dateObj.toDateString() === today.toDateString();
        const isFuture = dateObj > today;
        const isPast = dateObj < today && !isToday;

        getDayVisitAndVisitsByDate({ selectedDate: formattedDate })
            .then((result) => {
                if (result.hasDayVisit) {
                    this.todayVisits = result.visits.map(v => ({
                        ...v,
                        formattedPunchIn: this.formatDateTime(v.Punch_In_Date_Time__c),
                        formattedPunchOut: this.formatDateTime(v.Punch_Out_Date_Time__c),
                        cardClass: 'visit-card'
                    }));
                    this.showCreateVisitCard = true;
                    this.noVisitDataMessage = '';
                } else {
                    this.todayVisits = [];
                    this.showCreateVisitCard = false;
                    this.noVisitDataMessage = 'No data found for this date. Enjoy your day!';
                }

                if (isPast || isFuture) {
                    this.startDisabled = true;
                    this.endDisabled = true;
                    this.showCreateVisit = false;
                } else {
                    if (!result.hasDayVisit) {
                        this.startDisabled = false;
                        this.endDisabled = true;
                        this.showCreateVisit = false;
                    } else {
                        this.startDisabled = result.hasStarted;
                        this.endDisabled = result.hasEnded;
                        this.showCreateVisit = result.hasStarted && !result.hasEnded;
                    }
                }
            })
            .catch((error) => {
                console.error('Error fetching visits:', error);
            });
    }

    handleVisitClick(event) {
        const visitId = event.currentTarget.dataset.id;
        const visitName = event.currentTarget.dataset.name;

        this.selectedVisitId = visitId;
        this.selectedVisitName = visitName;

        this.todayVisits = this.todayVisits.map(v => ({
            ...v,
            cardClass: v.Id === visitId ? 'visit-card selected-visit-card' : 'visit-card'
        }));

        getFarmersByVisitId({ visitId })
            .then(data => {
                this.farmerList = data.map((farmer, i) => ({
                    ...farmer,
                    srNo: i + 1,
                    recordUrl: '/' + farmer.Id
                }));
            })
            .catch(error => {
                console.error('Farmer fetch error:', error);
            });

        getAccountsByVisitId({ visitId })
            .then(data => {
                this.accountList = data.map((acc, i) => ({
                    ...acc,
                    srNo: i + 1,
                    recordUrl: '/' + acc.Id
                }));
            })
            .catch(error => {
                console.error('Account fetch error:', error);
            });
    }

    formatDateTime(dateTimeString) {
        if (!dateTimeString) return '';
        const dt = new Date(dateTimeString);
        return dt.toLocaleString('en-IN', {
            day: '2-digit',
            month: 'short',
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
            hour12: true
        });
    }

    connectedCallback() {
        window.addEventListener('resize', this.refreshDates.bind(this));
    }

    disconnectedCallback() {
        window.removeEventListener('resize', this.refreshDates.bind(this));
    }

    refreshDates() {
        this.selectedDate = new Date(this.selectedDate);
    }

    get formattedSelectedDate() {
        return this.selectedDate.toLocaleDateString('en-GB', {
            day: '2-digit',
            month: 'long',
            year: 'numeric',
            weekday: 'long'
        });
    }

    get visibleDates() {
        const dates = [];
        const baseDate = new Date(this.selectedDate);
        baseDate.setDate(baseDate.getDate() + this.dateOffset);

        const isMobile = window.innerWidth <= 480;
        const range = isMobile ? 1 : 3;

        for (let i = -range; i <= range; i++) {
            const d = new Date(baseDate);
            d.setDate(baseDate.getDate() + i);

            const isSelected = d.toDateString() === this.selectedDate.toDateString();

            const label = d.toLocaleDateString('en-GB', {
                day: '2-digit',
                month: 'short'
            });

            dates.push({
                key: d.toDateString(),
                label: label,
                date: d.toISOString(),
                buttonClass: `date-btn${isSelected ? ' selected' : ''}`
            });
        }

        return dates;
    }

    handlePrev() {
        this.dateOffset -= 1;
    }

    handleNext() {
        this.dateOffset += 1;
    }

    handleDateClick(event) {
        const isoDate = event.currentTarget.dataset.date;
        const selectedDate = new Date(isoDate);
        this.selectedDate = selectedDate;
        this.dateOffset = 0;
        this.fetchVisitsForDate(selectedDate);
    }

    handleStartDay() {
        createDayVisitPlan()
            .then((result) => {
                this.startDisabled = true;
                this.endDisabled = false;
                this.showCreateVisit = true;
                this.showToast('Day Started', 'Have a great day ahead!', 'success');
            })
            .catch((error) => {
                this.showToast('Error Starting Day', error.body.message, 'error');
            });
    }

    handleEndDay() {
        endDayVisit()
            .then(() => {
                this.endDisabled = true;
                this.showCreateVisit = false;
                this.showToast('Day Ended', 'Good job today! See you tomorrow.', 'success');
            })
            .catch((error) => {
                this.showToast('Error Ending Day', error.body.message, 'error');
            });
    }

    handleCreateVisit() {
        createVisitForToday()
            .then((newVisit) => {
                const newFormattedVisit = {
                    ...newVisit,
                    formattedPunchIn: this.formatDateTime(newVisit.Punch_In_Date_Time__c),
                    formattedPunchOut: this.formatDateTime(newVisit.Punch_Out_Date_Time__c),
                    cardClass: 'visit-card'
                };

                if (this.todayVisits && Array.isArray(this.todayVisits)) {
                    this.todayVisits = [...this.todayVisits, newFormattedVisit];
                } else {
                    this.todayVisits = [newFormattedVisit];
                }

                this.showCreateVisitCard = true;

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Visit Created',
                        message: `Visit "${newVisit.Name}" created successfully.`,
                        variant: 'success',
                    })
                );
            })
            .catch((error) => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error creating visit',
                        message: error.body.message || 'Unknown error',
                        variant: 'error',
                    })
                );
            });
    }

    get farmerTabClass() {
        return this.isFarmerTab ? 'slds-is-active' : '';
    }

    get accountTabClass() {
        return this.isAccountTab ? 'slds-is-active' : '';
    }

    handleFarmerTab() {
        this.isFarmerTab = true;
        this.isAccountTab = false;
    }

    handleAccountTab() {
        this.isFarmerTab = false;
        this.isAccountTab = true;
    }

    handleCreateFarmer() {
        this.showToast('Farmer', 'Create Farmer clicked', 'info');
    }

    handleCreateAccount() {
        this.showToast('Account', 'Create Account clicked', 'info');
    }

    // On checkout button click
    handleCheckout(event) {
        event.stopPropagation();
        this.checkoutVisitId = event.currentTarget.dataset.id;
        this.showCheckoutModal = true;
    }

    // Modal handlers
    handleConfirmCheckout() {
        checkoutVisit({ visitId: this.checkoutVisitId })
            .then(() => {
                this.showToast('Checked out', 'Visit successfully checked out', 'success');
                this.showCheckoutModal = false;
                this.checkoutVisitId = null;
                this.fetchVisitsForDate(this.selectedDate); // Refresh data
            })
            .catch(error => {
                console.error('Checkout error:', error);
                this.showToast('Error', error.body.message || 'Failed to checkout', 'error');
            });
    }

    handleCancelCheckout() {
        this.showCheckoutModal = false;
        this.checkoutVisitId = null;
    }


    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }
}