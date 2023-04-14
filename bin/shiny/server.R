options(encoding = "UTF-8")
rm(list = ls())
suppressMessages(require(dplyr,quietly = T,warn.conflicts = F)) 
require(Seurat,quietly = T,warn.conflicts = F)
require(ggplot2,quietly = T,warn.conflicts = F)
require(ggsci,quietly = T,warn.conflicts = F)
require(ggpubr,quietly = T,warn.conflicts = F)
options(stringsAsFactors=F)
library(gridExtra)
library(shiny)
library(stringr)

Cap <- function(x) {
    s <- strsplit(x, " ")[[1]]
        paste(toupper(substring(s, 1, 1)), substring(s, 2), 
                        sep = "", collapse = " ")
}
BoldTheme <- function(){
  tt <- theme(axis.text = element_text(color=1,size = 12,face = "bold"),
  plot.title = element_text(hjust = 0.5,color=1,size = 15,face = "bold"),
  axis.title = element_text(color=1,size = 14,face = "bold"));
  return(tt)}

cleanMem <- function(n=10) { for (i in 1:n) gc() }
error_report = function(){
  gene <- unlist(strsplit(input$gene,"\n")) %>% unique()
  tryCatch(
    {FeaturePlot(data,features = gene,max.cutoff = "q90",cols = c("grey","red"))+
    NoLegend()+ggtitle(paste0(gene,"/",gene))},
    error = function(e) {reuturn("Enter gene name is not available!")}
    )}

function(input, output,session) {
  ##读取数据
  data <- readRDS("./data/H107-1vsH107-2_combined.rds")
  vals <- reactiveValues(p1=NULL,p2=NULL,p3=NULL,p4=NULL)
  cords <- reactiveValues(xy=NULL)
  observeEvent(  
    input$plot_click,
      {if(!is.null(input$plot_click))
          cords$xy <- input$plot_click[c('x', 'y')]
          })
  cluster = eventReactive(cords$xy,{
    d1 <- nearPoints(data.frame(cluster=Idents(data),data@reductions$umap@cell.embeddings), input$plot_click, xvar = "UMAP_1", yvar = "UMAP_2")
    cluster <- d1 %>% group_by(cluster) %>% summarise(n=n()) %>% top_n(1,n) %>% pull(cluster) %>% as.character()
  })
  cluster_data <- eventReactive(cluster(), {
    d = cluster()
    diff <- FindMarkers(data,ident.1=d,min.pct=0.5,only.pos=T)
    cluster_data = data.frame(gene=rownames(diff),cluster=d,diff,row.names = NULL) %>% arrange(-avg_log2FC)
  })
  output$distPlot <- renderPlot({
    dd <- data.frame(cluster=Idents(data),data@reductions$umap@cell.embeddings)
    dd.m <- dd %>% group_by(cluster) %>% summarise(UMAP_1=median(UMAP_1),UMAP_2=median(UMAP_2),.groups = "drop")
    #vals$p1 <- DimPlot(data)
    vals$p1 <- ggplot(dd,aes(x=UMAP_1,y=UMAP_2,color=cluster))+
        geom_point(size=0.5)+theme_bw()+ggtitle(data@project.name)+geom_text(data=dd.m,aes(label=cluster),size=8,color=1)
    vals$p1
  })
  output$diffData = renderDataTable({
    cluster_data()
  })
  observeEvent(input$gene,{
    output$fPlot <- renderPlot({
      gene <- unlist(strsplit(input$gene,"\n")) %>% unique()
      tryCatch(
        {vals$p2 <- FeaturePlot(data,features = gene,max.cutoff = "q90",cols = c("grey","red"))+
        NoLegend()+ggtitle(paste0(gene,"/",gene))},
        error = function(e) {message("Enter gene name is not available!")}
      )
      vals$p2
    })
  })
  output$cluster = renderPlot({
    gene <- unlist(strsplit(input$gene,"\n")) %>% unique()
    tryCatch(
        {vals$p3 <- VlnPlot(data, features = gene, pt.size = 0)},
        error = function(e) {message("Enter gene name is not available!")}
      )
    vals$p3
  })
  output$sample = renderPlot({
    gene <- unlist(strsplit(input$gene,"\n")) %>% unique()
    tryCatch(
        {vals$p4 <- VlnPlot(data, features = gene, group.by = "orig.ident", pt.size = 0)},
        error = function(e) {message("Enter gene name is not available!")}
      )
    vals$p4
  }) 
  output$export = downloadHandler(
    filename = "plots.zip",
    content = function(file){
      gene <- unlist(strsplit(input$gene,"\n")) %>% unique()
      # Set temporary working directory
      owd <- setwd(tempdir())
      on.exit(setwd(owd))
      #Save the histograms (a loop can be used here for a bunch of plots)
      ggsave('all.pdf', plot = vals$p1, device = "pdf", width = input$pwidth, height = input$pheight)
      ggsave(str_glue('{gene}.pdf'), plot = vals$p2, device = "pdf", width = input$pwidth, height = input$pheight)
      ggsave(str_glue('{gene}_cluster.pdf'), plot = vals$p3, device = "pdf", width = input$pwidth, height = input$pheight)
      ggsave(str_glue('{gene}_sample.pdf'), plot = vals$p4, device = "pdf", width = input$pwidth, height = input$pheight)
      # Zip them up
      zip(file, c('all.pdf', str_glue('{gene}.pdf'), str_glue('{gene}_cluster.pdf'), str_glue('{gene}_sample.pdf')))
    }
  )
  # output$downloadData <- downloadHandler(
  #     filename = function() {
  #       cluster_data = cluster_data(),
  #       paste(cluster_data[[1]],"_annotation.csv", sep="")
  #     },
  #     content = function(file) {
  #       cluster_data = cluster_data(),
  #       write.csv(cluster_data[[2]])
  #     }
  #   )
  session$onSessionEnded(function(){stopApp()})
}


