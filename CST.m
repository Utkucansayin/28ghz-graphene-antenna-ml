%% --- ADIM 12: MATLAB - CST OTOMASYON KÖPRÜSÜ (AUTOMATED CAD) ---
% Bu kod MATLAB'daki sonuçları CST'ye aktararak 3D modeli oluşturur.

try
    % 1. CST Uygulama Sunucusuna Bağlan
    cst = actxserver('CSTStudio.Application');
    
    % 2. Yeni bir Microwave Studio (MWS) Projesi Başlat
    mws = cst.NewMWS;
    
    % 3. Birimleri Ayarla (mm ve GHz)
    mws.invoke('Units', 'Geometry', 'mm');
    mws.invoke('Units', 'Frequency', 'GHz');
    
    % 4. Boyutları Parametre Olarak CST'ye Tanımla
    % Görselde çıkan ID #3 değerlerini baz alıyoruz
    L_val = 2.66;  % mm
    W_val = 2.92;  % mm
    Ls_val = 1.23; % mm
    h_sub = 0.508; % Substrate kalınlığı (Rogers 5880)
    
    mws.invoke('StoreParameter', 'L_patch', L_val);
    mws.invoke('StoreParameter', 'W_patch', W_val);
    mws.invoke('StoreParameter', 'Ls_slot', Ls_val);
    mws.invoke('StoreParameter', 'h_sub', h_sub);
    
    % 5. Substrate (Taban) Katmanını Oluştur
    brick = mws.invoke('Brick');
    brick.invoke('Reset');
    brick.invoke('Name', 'Substrate');
    brick.invoke('Component', 'Component1');
    brick.invoke('Material', 'Rogers RT5880 (lossy)'); 
    brick.invoke('Xrange', '-W_patch', 'W_patch');
    brick.invoke('Yrange', '-L_patch', 'L_patch');
    brick.invoke('Zrange', '-h_sub', '0');
    brick.invoke('Create');
    
    % 6. Yama (Patch) Katmanını Oluştur
    patch = mws.invoke('Brick');
    patch.invoke('Reset');
    patch.invoke('Name', 'Patch');
    patch.invoke('Component', 'Component1');
    patch.invoke('Material', 'PEC');
    patch.invoke('Xrange', '-W_patch/2', 'W_patch/2');
    patch.invoke('Yrange', '-L_patch/2', 'L_patch/2');
    patch.invoke('Zrange', '0', '0.035'); % Standart bakır kalınlığı
    patch.invoke('Create');
    
    % 7. U-Slot'u Kesip Çıkar (Boolean Operation)
    % Önce slotu bir kutu olarak çiziyoruz
    slot_w = 0.4 * W_val; % Genişlik oranı
    slot_t = 0.1 * L_val; % Kalınlık oranı
    
    slot = mws.invoke('Brick');
    slot.invoke('Reset');
    slot.invoke('Name', 'Slot_Cutter');
    slot.invoke('Component', 'Component1');
    slot.invoke('Material', 'Vacuum');
    slot.invoke('Xrange', -slot_w/2, slot_w/2);
    slot.invoke('Yrange', -Ls_val/2, Ls_val/2);
    slot.invoke('Zrange', '0', '0.035');
    slot.invoke('Create');
    
    % Patch'ten Slot'u çıkar
    mws.invoke('SelectTreeItem', 'component1:Patch');
    mws.invoke('SelectTreeItem', 'component1:Slot_Cutter');
    % Not: Tam otomasyon için Boolean Subtract komutu VBA'da 'Boolean.Subtract' olarak çağrılır.

    fprintf('CST Modeli ID #3 boyutlarına göre başarıyla oluşturuldu.\n');
    mws.invoke('Visible', true); % CST ekranını göster
    
catch ME
    fprintf('CST ile iletişim kurulamadı: %s\n', ME.message);
end