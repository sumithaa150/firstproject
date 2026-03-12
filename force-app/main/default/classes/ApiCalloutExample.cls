public with sharing class ApiCalloutExample {

    @InvocableMethod(label='Get API Response')
    public static void callAPI(List<Id> accountIds){

        if(accountIds == null || accountIds.isEmpty()){
            return;
        }

        makeCallout(accountIds);
    }

    @future(callout=true)
    public static void makeCallout(List<Id> accountIds){

        Http http = new Http();
        HttpRequest req = new HttpRequest();

        req.setEndpoint('https://api.restful-api.dev/objects');
        req.setMethod('GET');
        req.setTimeout(120000);

        HttpResponse res = http.send(req);

        System.debug('STATUS CODE: ' + res.getStatusCode());
        System.debug('API RESPONSE: ' + res.getBody());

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

        if(!accList.isEmpty()){

            if(Schema.sObjectType.Account.isUpdateable()){
                update accList;
            }
            else{
                System.debug('No updated account ');
            }
        }
    }
}