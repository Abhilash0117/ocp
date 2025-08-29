({
    doInit: function(component, event, helper) {  
        const isMobile = $A.get("$Browser.formFactor") === "PHONE";
        component.set("v.isMobile", isMobile);

        if (!isMobile) {
            const workspaceAPI = component.find("workspace");
            workspaceAPI.getFocusedTabInfo()
                .then(response => {
                    component.set('v.newTabId', response.tabId);
                })
                .catch(error => {
                    console.error(error);
                });
        }
    },

    handleTrialCreated: function(component, event, helper) {
        const trialId = event.getParam('trialId');
        const isMobile = component.get("v.isMobile");

        if (isMobile) {
            const navEvt = $A.get("e.force:navigateToSObject");
            navEvt.setParams({
                "recordId": trialId,
                "slideDevName": "related"
            });
            navEvt.fire();
        } else {
            
            const workspaceAPI = component.find("workspace");

            workspaceAPI.openTab({
                pageReference: {
                    type: "standard__recordPage",
                    attributes: {
                        recordId: trialId,
                        actionName: "view"
                    }
                },
                focus: true
            }).then(() => {
                workspaceAPI.closeTab({ tabId: component.get('v.newTabId') });
            }).catch(error => {
                console.error(error);
            });
        }
    }
});