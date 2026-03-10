public with sharing class StockPriceService {

    // Wrapper class to parse JSON response
    public class StockPriceWrapper {
        public String symbol;
        public Decimal price;
    }

    // Invocable method for Flow
    @InvocableMethod(label='Get Stock Price' description='Retrieves the real-time stock price for a given ticker symbol.')
    public static List<Decimal> getStockPrice(List<String> tickerSymbols) {
        Decimal stockPrice;
        
        try {
            // Construct the callout URL using Named Credential
            String endpoint = 'callout:Stock_API/v1/price?symbol=' + tickerSymbols[0];

            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            req.setHeader('Content-Type', 'application/json');

            Http http = new Http();
            HttpResponse res = http.send(req);

            if(res.getStatusCode() == 200){
                // Deserialize JSON response
                StockPriceWrapper data = (StockPriceWrapper) JSON.deserialize(res.getBody(), StockPriceWrapper.class);
                stockPrice = data.price;
            } else {
                System.debug('API Error: ' + res.getStatusCode() + ' ' + res.getStatus());
            }
        } catch(Exception e){
            System.debug('Exception during callout: ' + e.getMessage());
        }

        // Return the stock price in a List (required for InvocableMethod)
        List<Decimal> result = new List<Decimal>();
        result.add(stockPrice);
        return result;
    }
}