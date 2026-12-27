import Toybox.Communications;
import Toybox.Lang;
import Toybox.StringUtil;

// screenshots.jungle swaps this module for one that returns made-up data.
(:background, :live)
module Http {
    function getJson(url as String, callback as Method) as Void {
        Communications.makeWebRequest(url, null, {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :headers => {"Authorization" => "Basic " + StringUtil.encodeBase64("API_KEY:" + Secrets.API_KEY)},
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        }, callback);
    }
}
