public with sharing class ApiCalloutExampleFlow {

    @InvocableMethod(label='Call API From Flow')
    public static void processAccounts(List<Id> accountIds){

        if(accountIds == null || accountIds.isEmpty()){
            return;
        }

        callAPIAsync(accountIds);
    }

    @future(callout=true)
    public static void callAPIAsync(List<Id> accountIds){

        Http http = new Http();
        HttpRequest req = new HttpRequest();

        req.setEndpoint('https://api.restful-api.dev/objects');
        req.setMethod('GET');
        req.setTimeout(120000);

        HttpResponse res = http.send(req);

        String formatted;

        if(res.getStatusCode() == 200){

            List<Object> objList =
            (List<Object>) JSON.deserializeUntyped(res.getBody());

            List<String> lines = new List<String>();

            for(Object obj : objList){

                Map<String,Object> mapObj =
                (Map<String,Object>) obj;

                lines.add(
                    'ID: ' + mapObj.get('id') +
                    ' ;Name: ' + mapObj.get('name') +
                    ' ;Data: ' + mapObj.get('data')
                );
            }

            formatted = String.join(lines,'\n');
        }
        else{
            formatted = 'API call failure';
        }

        List<Account> accList = new List<Account>();

        for(Id accId : accountIds){

            accList.add(
                new Account(
                    Id = accId,
                    API_Response__c = formatted
                )
            );
        }

        if(!accList.isEmpty() && Schema.sObjectType.Account.isUpdateable()){
            update accList;
        }
    }
}