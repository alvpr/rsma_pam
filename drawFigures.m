function drawFigures(d,folder)
%DRAWFIGURES Display Figures 1-4 or save them without opening windows.
%   drawFigures(load("figures/results.mat"))
arguments
    d (1,1) struct
    folder (1,1) string = ""
end
if folder ~= "" && ~isfolder(folder), mkdir(folder); end
colors = [0.02 0.34 0.60; 0.82 0.26 0.08; 0.01 0.52 0.41; 0.51 0.27 0.67];
for k = 1:4
    fig = figure('Color','w','Visible','off','NumberTitle','off', ...
        'Name',"Figure "+k,'Position',[50 60 730+350*(k==1) 485]);
    if k==1
        tiledlayout(1,2,'TileSpacing','compact','Padding','compact')
        for j=1:2
            ax = nexttile;
            imagesc(ax,d.rho,d.gammaDb,d.delta(:,:,j))
            axis xy
            hold on
            contour(d.rho,d.gammaDb,d.delta(:,:,j),[0 0],'k','LineWidth',1.6)
            lim = max(abs(d.delta(:,:,j)),[],'all');
            clim([-lim lim])
            colormap(ax,interp1([0 .5 1],[.12 .32 .62;1 1 .96;.77 .24 .06],linspace(0,1,257)))
            bar = colorbar;
            bar.Label.String = '\Delta R_{sum} (bps/Hz)';
            xlabel('\rho')
            ylabel('Channel strength ratio \gamma (dB)')
            title(sprintf('(%c)   M = %d,  SNR = %d dB',96+j,d.mapM(j),d.mapSNR(j)))
            text(.5,-1.7,'QAM higher','HorizontalAlignment','center','FontWeight','bold')
            text(.5,-8.4,'PAM higher','HorizontalAlignment','center','FontWeight','bold','Color','w')
            set(ax,'FontSize',11,'Layer','top')
        end
    elseif k==2 || k==3
        hold on
        if k==2
            x = d.rateDb;
            y = d.rates;
            labels = ["Sum","Common","Private 1","Private 2"];
            t = d.rateT;
            ylabel('Rate (bps/Hz)')
            ylim([0 12.2])
            title('M = 16,  \rho = 0.5,  \gamma = 0 dB')
        else
            x = d.serDb;
            y = d.ser;
            y(y==0) = NaN;
            labels = ["Common","Private 1","Private 2"];
            t = d.serT;
            ylabel('Symbol error rate')
            set(gca,'YScale','log')
            ylim([1e-4 1])
            title('M = 16,  \rho = 0.7,  \gamma = -6 dB')
        end
        styles = ["-o","--v"];
        for j=1:2
            for u=1:numel(labels)
                if k==2 && u==4, continue, end % Equal channels give R11 = R22.
                label = labels(u);
                if k==2 && u==3, label = "Private (both users)"; end
                plot(x,y(:,u,j),styles(j),'Color',colors(u,:), ...
                    'LineWidth',1.6,'MarkerIndices',j:3:numel(x),'MarkerSize',5, ...
                    'DisplayName',d.schemes(j)+"  "+label)
            end
        end
        subtitle(sprintf('Common power fraction    QAM %.1f    /    PAM %.1f',t))
        xlabel('SNR (dB)')
        xlim([x(1) x(end)])
        finishAxes()
    else
        hold on
        styles = ["-","--"];
        for j=1:2
            for u=1:numel(d.fadingDb)
                x = sort(d.fadingRate(:,u,j));
                n = numel(x);
                stairs([0;x;12],[1;(n-1:-1:0)'/n;0],styles(j), ...
                    'Color',colors(u,:),'LineWidth',1.7, ...
                    'DisplayName',d.schemes(j)+"   "+d.fadingDb(u)+" dB")
            end
        end
        xlabel('Sum rate threshold r (bps/Hz)')
        ylabel('Pr(R_{sum} > r)')
        title('Rayleigh fading,  M = 16,  SNR = 30 dB')
        xlim([0 12])
        ylim([0 1])
        finishAxes()
    end
    if folder == ""
        fig.Visible = 'on';
    else
        stem = fullfile(folder,"figure0"+k);
        exportgraphics(fig,stem+".png",'Resolution',200,'Padding',14)
        exportgraphics(fig,stem+".pdf",'ContentType','vector','Padding',14)
        close(fig)
    end
end
end

function finishAxes()
grid on
box on
set(gca,'FontSize',11,'GridAlpha',.16)
legend('Location','southoutside','NumColumns',2,'Box','off')
end
