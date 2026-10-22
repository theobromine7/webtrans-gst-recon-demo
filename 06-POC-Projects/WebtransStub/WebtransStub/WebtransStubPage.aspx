<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="WebtransStubPage.aspx.vb" Inherits="WebtransStub.WebtransStubPage" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <style>
        .container {
          position: relative;
          overflow: hidden;
          width: 100%;
          padding-top: 56.25%; /* 16:9 Aspect Ratio (divide 9 by 16 = 0.5625) */
          border: 1px solid red;
        }

        /* Then style the iframe to fit in the container div with full height and width */
        .responsive-iframe {
          position: absolute;
          top: 0;
          left: 0;
          bottom: 0;
          right: 0;
          width: 100%;
          height: 100%;
        }

        iframe {
          padding: 0;
          margin: 0;
          border: 0;
        }
    </style>
    <script>
        window.addEventListener(
            "message",
            (event) => {
                console.log("Got message from " + event.origin);
                if (event.origin === "http://localhost:83") {
                    console.log("Processing message from " + event.origin);
                    return "this is return value";
                }
            },
            false,
         );
         function display() {
            alert("Hello World ! You child iframe called me as parent !!");
             return "return value";
         }
    </script>
</head>
<body>
    <h3 style="margin-top: 7px; margin-bottom: 7px; text-align: center;">Webtrans stub page (Dot.net 4.x web site)</h3>
    <form id="form1" runat="server">
    <div>
    </br>
    Welcome to Webtrans WebForms Stub Page:</br>
	
    1) Our current dot.net 4.x website and it has all pages, logged in session data</br>
	2) Below iframe load Dot.net core web site which will have all newly developed pages in Angular 16</br>		
    </br></br>
    The java script function say 'getLegacySessionData()' will be called by each Angular page on page load.
    </div>
    </br></br>
    <div class="container">
      <iframe class="responsive-iframe" src="http://localhost:83/index.html"></iframe>
    </div
    </form>
</body>
</html>
