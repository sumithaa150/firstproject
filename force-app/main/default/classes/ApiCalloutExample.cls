public with sharing class ApiCalloutExample {

    public static String callAndFormat() {
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://api.restful-api.dev/objects');
        req.setMethod('GET');
        req.setTimeout(120000);

        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {

            List<Object> objList =
                (List<Object>) JSON.deserializeUntyped(res.getBody());

            List<String> lines = new List<String>();

            for (Object obj : objList) {

                Map<String,Object> mapObj =
                    (Map<String,Object>) obj;

                lines.add(
                    'ID: ' + mapObj.get('id') +
                    ' ;Name: ' + mapObj.get('name')+
                    ' ;Data :'+mapObj.get('data')
                );
            }

            return String.join(lines, '\n');
        }

        return 'API call failure';
    }
}