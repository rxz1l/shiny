options(encoding = "UTF-8")
rm(list = ls())
library(shiny)
library(dplyr)
fluidPage(
    titlePanel(
        fluidRow(column(10,"Peanut platform"), 
            column(1,img(src = "gl.png", height = 100, width = 180))
        )
    ),
    sidebarLayout(
        sidebarPanel(
            textInput("gene", "Gene list: input gene symbols", ""),
            width = 3
        ),
        mainPanel(
            tabsetPanel(type = "tabs",
                tabPanel("Plot", 
                    fluidRow(column(6,plotOutput("distPlot",height="500px",click = "plot_click") %>% shinycssloaders::withSpinner()),
                        column(6,plotOutput("fPlot",height="500px") %>% shinycssloaders::withSpinner())),
                    fluidRow(column(6,plotOutput("cluster",height="500px") %>% shinycssloaders::withSpinner()),
                        column(6,plotOutput("sample",height="500px") %>% shinycssloaders::withSpinner())),
                    fluidRow(column(3,numericInput("pheight", "Output pdf height:", 7, min = 7, max = 100)),
                        column(3,numericInput("pwidth", "Output pdf width:", 7, min = 7, max = 100)),
                        column(3,downloadButton('export',label="Download PDF")))),
                tabPanel("Table", dataTableOutput("diffData") %>% shinycssloaders::withSpinner())
            )
	    )
    )
)