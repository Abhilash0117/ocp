({
    doInit: function(component, event, helper) {
        var pageRef = component.get("v.pageReference");
        var trialId = null;

        if (pageRef) {
            if (pageRef.attributes && pageRef.attributes.recordId) {
                trialId = pageRef.attributes.recordId;
            } else if (pageRef.state && pageRef.state.recordId) {
                trialId = pageRef.state.recordId;
            } else if (pageRef.state && pageRef.state.defaultFieldValues) {
                var params = pageRef.state.defaultFieldValues.split(',');
                params.forEach(function(p) {
                    var pair = p.split('=');
                    if (pair[0].trim() === 'Trial__c') {
                        trialId = pair[1].trim();
                    }
                });
            }
        }

        $A.createComponent(
            "c:trialUsageNewButtonOverride",
            {
                recordId: trialId
            },
            function(content, status) {
                if (status === "SUCCESS") {
                    const overlayLib = component.find('overlayLib');
                    overlayLib.showCustomModal({
                        header: "Trial Usage",
                        body: content,
                        showCloseButton: true,
                        cssClass: "slds-modal_medium"
                    });
                } else {
                    console.error("Failed to load component:", status);
                }
            }
        );
    }
})