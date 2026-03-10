trigger DetectKeywords on Case (before insert, before update) {
List<String> keywords = new List<String>{'gas leak'};

    for (Case c : Trigger.new) {
        String textToScan = (c.Subject != null ? c.Subject : '') + ' ' +
                            (c.Description != null ? c.Description : '');

        textToScan = textToScan.toLowerCase();  

        Boolean foundKeyword = false;

        for (String keyword : keywords) {
            if (textToScan.contains(keyword.toLowerCase())) {
                foundKeyword = true;
                break;
            }
        }

        c.Is_Emergency__c = foundKeyword;
    }
}