import { useState } from 'react';
import { QRCodeSVG } from 'qrcode.react';
import { useAuthStore } from '../../store/authStore';
import { Download, Link as LinkIcon, Copy, Check } from 'lucide-react';

export function QRCodesPage() {
  const { profile } = useAuthStore();
  const [copied, setCopied] = useState(false);

  // Mock data
  const partnerId = profile?.id || 'partner-123';
  const referralLink = `${window.location.origin}/cadastro?ref=${partnerId}`;
  const clientLink = `${window.location.origin}/cliente?partner=${partnerId}`;

  const handleCopy = (text: string) => {
    navigator.clipboard.writeText(text);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  const downloadQRCode = (id: string, name: string) => {
    const svg = document.getElementById(id);
    if (!svg) return;
    
    const svgData = new XMLSerializer().serializeToString(svg);
    const canvas = document.createElement('canvas');
    const ctx = canvas.getContext('2d');
    const img = new Image();
    
    img.onload = () => {
      canvas.width = img.width;
      canvas.height = img.height;
      ctx?.drawImage(img, 0, 0);
      const pngFile = canvas.toDataURL('image/png');
      
      const downloadLink = document.createElement('a');
      downloadLink.download = `${name}-qrcode.png`;
      downloadLink.href = `${pngFile}`;
      downloadLink.click();
    };
    
    img.src = 'data:image/svg+xml;base64,' + btoa(svgData);
  };

  return (
    <div>
      <div className="mb-8">
        <h1 className="text-2xl font-bold text-gray-900">Meus QR Codes e Links</h1>
        <p className="mt-1 text-sm text-gray-500">
          Compartilhe seus links ou QR Codes para captar novos clientes e parceiros.
        </p>
      </div>

      <div className="grid grid-cols-1 gap-8 lg:grid-cols-2">
        {/* Client QR Code */}
        <div className="bg-white shadow rounded-lg p-6 flex flex-col items-center">
          <h2 className="text-lg font-medium text-gray-900 mb-2">Captação de Clientes</h2>
          <p className="text-sm text-gray-500 text-center mb-6">
            Use este QR Code em seus materiais de marketing para que clientes solicitem propostas.
          </p>
          
          <div className="bg-white p-4 rounded-xl shadow-sm border border-gray-100 mb-6">
            <QRCodeSVG 
              id="client-qr"
              value={clientLink} 
              size={200}
              level="H"
              includeMargin={true}
            />
          </div>

          <div className="w-full space-y-4">
            <div className="flex items-center space-x-2">
              <input
                type="text"
                readOnly
                value={clientLink}
                className="flex-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm bg-gray-50 p-2 border"
              />
              <button
                onClick={() => handleCopy(clientLink)}
                className="inline-flex items-center p-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50"
              >
                {copied ? <Check className="h-5 w-5 text-green-500" /> : <Copy className="h-5 w-5 text-gray-400" />}
              </button>
            </div>
            
            <button
              onClick={() => downloadQRCode('client-qr', 'clientes')}
              className="w-full flex justify-center items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-indigo-600 hover:bg-indigo-700"
            >
              <Download className="h-4 w-4 mr-2" />
              Baixar QR Code
            </button>
          </div>
        </div>

        {/* Partner QR Code */}
        <div className="bg-white shadow rounded-lg p-6 flex flex-col items-center">
          <h2 className="text-lg font-medium text-gray-900 mb-2">Indicação de Parceiros</h2>
          <p className="text-sm text-gray-500 text-center mb-6">
            Convide outros parceiros e ganhe comissão sobre as vendas deles.
          </p>
          
          <div className="bg-white p-4 rounded-xl shadow-sm border border-gray-100 mb-6">
            <QRCodeSVG 
              id="partner-qr"
              value={referralLink} 
              size={200}
              level="H"
              includeMargin={true}
            />
          </div>

          <div className="w-full space-y-4">
            <div className="flex items-center space-x-2">
              <input
                type="text"
                readOnly
                value={referralLink}
                className="flex-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm bg-gray-50 p-2 border"
              />
              <button
                onClick={() => handleCopy(referralLink)}
                className="inline-flex items-center p-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50"
              >
                {copied ? <Check className="h-5 w-5 text-green-500" /> : <Copy className="h-5 w-5 text-gray-400" />}
              </button>
            </div>
            
            <button
              onClick={() => downloadQRCode('partner-qr', 'parceiros')}
              className="w-full flex justify-center items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-indigo-600 hover:bg-indigo-700"
            >
              <Download className="h-4 w-4 mr-2" />
              Baixar QR Code
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
