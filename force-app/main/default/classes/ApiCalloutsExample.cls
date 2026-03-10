//Get
public class ApiCalloutsExample {
    public static void makeApiCallouts() {
    
        // the salesforce class used to perform HTTP callout.
        Http http = new Http();// create new http object in memory.This object will send request.
        
        // the request that needs to send. create an empty http request object.
        HttpRequest request = new HttpRequest();
        
        // Use the full URL here (the base part must match the Remote Site URL)
        request.setEndpoint('https://api.restful-api.dev/objects');// which tells the salesforce where to send request, the url
        
        request.setMethod('GET');//get,post,put,delete
        
        // maximum of 2 mins the salesforce will wait for the response
        request.setTimeout(120000); 

        try {
            // HttpResponse-the object representing the serves reply.
            // http.send(request)-send the request and wait for reply
            HttpResponse response = http.send(request);
            // 200 represents success or OK.
            if (response.getStatusCode() == 200) {
                
              List<Object> results = (List<Object>) JSON.deserializeUntyped(response.getBody());
              System.debug('Parsed List: ' + results);

                // Further processing of data can be done here
            } else {
                System.debug('API callout failed with status code: ' + response.getStatusCode());
            }
        } catch (System.CalloutException e) {
            // Handle any exceptions, such as network errors
            System.debug('Callout Error: ' + e.getMessage());
        }
    }
}
// HTTP callout : apex calling an external server using HTTP(get,post,put,delete).Salesforce code (apex)making a request to an external web service or API over the internet.