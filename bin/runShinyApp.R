# message('library paths:\n', paste('... ', .libPaths(), sep='', collapse='\n'))

# shiny::runApp('./shiny/', port = 10002, launch.browser=TRUE)
message('library paths:\n', paste('... ', .libPaths(), sep='', collapse='\n'))

chrome.portable = file.path(getwd(),
'bin/GoogleChromePortable/App/Chrome-bin/chrome.exe')
# chrome.portable = "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe"
# launch.browser = function(appUrl, browser.path=chrome.portable) {
#     message('Browser path: ', browser.path)
#     shell(sprintf('"%s" %s', browser.path, appUrl))
# }
browseURL =function(appUrl,chrome.portabler=chrome.portable){utils::browseURL(appUrl,browser=chrome.portable)} 
shiny::runApp('./bin/shiny/', launch.browser = browseURL)