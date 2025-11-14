import React, { useEffect, useState } from 'react';
import * as signalR from '@microsoft/signalr';
import axios from 'axios';
import './App.css';

const API_URL = process.env.REACT_APP_API_URL || 'http://localhost:8080';
const SIGNALR_URL = process.env.REACT_APP_SIGNALR_URL || 'http://localhost:8080';

function App() {
  const [products, setProducts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [connection, setConnection] = useState(null);
  const [notifications, setNotifications] = useState([]);

  useEffect(() => {
    // Fetch products
    fetchProducts();

    // Setup SignalR connection
    const newConnection = new signalR.HubConnectionBuilder()
      .withUrl(`${SIGNALR_URL}/hubs/notifications`, {
        skipNegotiation: true,
        transport: signalR.HttpTransportType.WebSockets
      })
      .withAutomaticReconnect()
      .build();

    setConnection(newConnection);
  }, []);

  useEffect(() => {
    if (connection) {
      connection.start()
        .then(() => {
          console.log('SignalR Connected');

          connection.on('ProductUpdated', (productId, data) => {
            console.log('Product updated:', productId, data);
            addNotification(`Product ${productId} updated`);
            fetchProducts();
          });

          connection.on('InventoryUpdated', (storeId, data) => {
            console.log('Inventory updated:', storeId, data);
            addNotification(`Inventory updated for store ${storeId}`);
          });
        })
        .catch(err => console.error('SignalR Connection Error: ', err));
    }

    return () => {
      if (connection) {
        connection.stop();
      }
    };
  }, [connection]);

  const fetchProducts = async () => {
    try {
      setLoading(true);
      const response = await axios.get(`${API_URL}/api/products`);
      setProducts(response.data);
    } catch (error) {
      console.error('Error fetching products:', error);
      addNotification('Error fetching products');
    } finally {
      setLoading(false);
    }
  };

  const addNotification = (message) => {
    setNotifications(prev => [...prev, { message, timestamp: new Date() }]);
    setTimeout(() => {
      setNotifications(prev => prev.slice(1));
    }, 5000);
  };

  return (
    <div className="App">
      <header className="App-header">
        <h1>🛒 Lidl Retail Application</h1>
        <p>Real-time Product Management System</p>
      </header>

      {notifications.length > 0 && (
        <div className="notifications">
          {notifications.map((notif, index) => (
            <div key={index} className="notification">
              {notif.message}
            </div>
          ))}
        </div>
      )}

      <main className="App-main">
        {loading ? (
          <div className="loading">Loading products...</div>
        ) : (
          <div className="products-grid">
            {products.length === 0 ? (
              <div className="no-products">
                <p>No products available</p>
                <p className="hint">Add products via the API to see them here</p>
              </div>
            ) : (
              products.map(product => (
                <div key={product.id} className="product-card">
                  {product.imageUrl && (
                    <img src={product.imageUrl} alt={product.name} />
                  )}
                  <div className="product-info">
                    <h3>{product.name}</h3>
                    <p className="product-category">{product.category}</p>
                    {product.description && (
                      <p className="product-description">{product.description}</p>
                    )}
                    <div className="product-price">
                      {product.discountPrice ? (
                        <>
                          <span className="original-price">${product.price}</span>
                          <span className="discount-price">${product.discountPrice}</span>
                        </>
                      ) : (
                        <span className="price">${product.price}</span>
                      )}
                    </div>
                    <div className={`stock-status ${product.inStock ? 'in-stock' : 'out-of-stock'}`}>
                      {product.inStock ? '✓ In Stock' : '✗ Out of Stock'}
                    </div>
                  </div>
                </div>
              ))
            )}
          </div>
        )}
      </main>

      <footer className="App-footer">
        <p>Powered by Azure • Terraform • SignalR • Cosmos DB</p>
        <p className="environment">Environment: {process.env.REACT_APP_ENVIRONMENT || 'development'}</p>
      </footer>
    </div>
  );
}

export default App;
