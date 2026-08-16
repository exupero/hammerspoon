(local webview {})

; FIXME wv.html doesn't exist
(comment
  (local scittle-html
    (with-open [f (io.open "wv.html" :r)]
      (when f (f:read :*a)))))

; Use like like this:
;
; (let [(view uc) (webview.scittle "(require '[reagent.core :as r] '[reagent.dom :as rdom])
; (def state (r/atom {:clicks 0}))
; (defn my-component []
;  [:div
;   [:p \"Clicks: \" (:clicks @state)]
;   [:p
;    [:button {:on-click (fn [_]
;                          (swap! state update :clicks inc)
;                          (js/sendData (@state :clicks)))}
;     \"Click me!\"]]])
; (rdom/render [my-component] (.getElementById js/document \"app\"))")]
;   (uc:setCallback (fn [input]
;                     (print (hs.inspect input)))))
(comment
  (fn webview.scittle [script]
    (let [id (.. "id" (: (hs.host.uuid) :gsub "-" ""))
          screen (. (hs.screen.allScreens) 2)
          pt (. (screen:frame) :topleft)
          rect (hs.geometry.rect [(+ pt.x 10) (+ pt.y 30)] "600x400")
          uc (hs.webview.usercontent.new id)]
      (values
        (-> (hs.webview.new rect {:developerExtrasEnabled true} uc)
            (: :windowStyle (bor hs.webview.windowMasks.titled hs.webview.windowMasks.closable hs.webview.windowMasks.HUD))
            (: :deleteOnClose true)
            (: :allowTextEntry true)
            (: :html (string.format scittle-html id script))
            (: :show))
        uc))))

(var devdocs-webview nil)

(fn webview.devdocs []
  (if (and devdocs-webview (devdocs-webview:hswindow))
    (if (-> (devdocs-webview:hswindow) (: :isVisible))
      (devdocs-webview:hide)
      (do
        (devdocs-webview:show)
        (devdocs-webview:bringToFront)))
    (let [frame (-> (hs.screen.mainScreen) (: :frame))
          width 900
          height 700
          rect (hs.geometry.rect (+ frame.x (/ (- frame.w width) 2))
                                 (+ frame.y (/ (- frame.h height) 2))
                                 width
                                 height)]
      (set devdocs-webview (-> (hs.webview.new rect)
                               (: :url "https://devdocs.io")
                               (: :windowStyle {:titled :closable :resizable :miniturizable})
                               (: :allowGestures true)
                               (: :allowNewWindows false)
                               (: :allowTextEntry true)
                               (: :navigationCallback (fn [action webview nav-id error]
                                                        (when (= action :didFinishNavigation)
                                                          (hs.timer.doAfter 0.2 #(webview:bringToFront true))
                                                          (hs.timer.doAfter 0.1 #(hs.eventtap.keyStroke {} "/" 0)))))
                               (: :show)))
      (devdocs-webview:bringToFront true)
      (let [win (devdocs-webview:hswindow)]
        (when win
          (-> (hs.application.get :Hammerspoon) (: :activate true))
          (win:focus))))))

webview
